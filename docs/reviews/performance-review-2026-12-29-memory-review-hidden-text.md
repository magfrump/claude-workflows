Commit: febb5ae9 (with the drafted fix, it2/new.sh)

# Performance Review: fix/memory-review-hidden-text, pass 2, with the drafted time limit

**Scope:** `git diff main...HEAD` plus the drafted `mgit` change. Line numbers below are those of `it2/new.sh`; in febb5ae9 they are one higher from `memory_prepare` on.
**Date:** 2026-12-29
**Based on:** fcsum2.md (fact-check pass 2)

**Result:** nothing Critical, nothing High, 2 Medium, 1 Low, 3 Informational. The draft closes the hours-long `.gitattributes` case. I would change two things before landing. Neither adds a line to the launcher, and I ran both changes together.
1. Limit `git add` only, not every git call.
2. Count folders in the 5,000 limit.

### Data Flow and Hot Paths

The review runs twice per launch, in the foreground. It holds up the start of Claude, and after the session it holds up the exit scan. It is a cold path by call count. It still blocks a step that matters, so I escalated Macro/Cold findings from Low where the cost is seconds or more, or where the review fails.

N is what a session leaves in `tree/`: at most 500,000 bytes and 5,000 files. The number of folders and the length of paths have no limit. The largest memory at hand is 57 KB in 35 files.

All times are on this machine (16 cores, git 2.39.5, load average 7 to 30 from other reviews). Each is a single run unless noted.

**Longest review**

| Tree, both sides at or near the limits | git add | the three diffs | restore on discard | whole review |
|---|---|---|---|---|
| 5,000 two-byte files, each below 17 folders of its own with 200-byte names | 4.5 s | 5.4 + 3.9 + 4.2 s | 16.4 s | **40.4 s** |
| 49-byte attributes file, 60 folders deep | stopped at 30 s | not reached | short | 31 s |
| 4,990 files in one deep folder, all replaced | 0.5 s | 2.6 + 3.1 + 3.4 s | 0.8 s | 11.0 s |
| 500 KB of blank and one-letter lines | 0.03 s | 2.6 + 2.6 + 2.8 s | 0.02 s | 8.3 s |
| 999 files replaced by 999 others (git's rename search) | 0.1 s | 2.6 + 2.7 + 2.3 s | 0.1 s | about 8 s (sum of the calls) |
| 4,900 plain notes, all rewritten | 1.1 s | 0.5 + 0.4 + 0.4 s | 0.4 s | 3.1 s |

- **Formal bound of the draft:** 9 git calls on a keep or a discard, 11 when a keep fails and is then discarded. That is 11 × 30 = 330 s, plus the unlimited steps outside git. I found no content that comes near it.
- **Slow text:** I tried 22 other shapes of text at 200 KB. None was slower than blank plus one-letter lines.
- **Built-in diff drivers:** I did not test these from a tree's `.gitattributes`. The fact-check says the tree-to-tree diffs do not match those patterns.

### Findings

#### 1. The 30-second limit on the diffs turns a paused terminal or a slow host into a failed review

**Severity:** Medium
**Location:** `it2/new.sh:856,861` (`mgit`), with effect at `:910-912` (the diffs) and `:1165` (the launch refusal)
**Move:** Contention point (a time limit held across a pipe to the terminal)
**Classification:** Macro / Cold, escalated because it blocks the launch
**Confidence:** High (executed)
**Baseline:** a review of a 358 KB change took 0.35 s when nothing paused its output
**Legibility-target:** for-author

The diff that is shown writes through a pipe to the terminal: `mgit "$r" "${d[@]}" "$tree" -- | cat -v | { head -c "$max" && cat >/dev/null; } || return 1`. If the owner pauses the output (Ctrl-S, or scroll mode in some terminals), git blocks on the full pipe while its 30 seconds run.

- **Executed:** with an honest 358 KB change and a reader that stopped for 35 s, the draft ended with `rc=1` in the middle of the text. At launch that means "the memory review did not finish; not starting Claude Code".
- **Size needed:** more output than the pipes hold, roughly 130 KB by my estimate. Today's 57 KB memory would not reach it.
- **Slow host:** a diff of the slowest text takes about 2.7 s. An 11-fold slowdown would hit the limit, and every later launch would hit it again. With the limit lowered to 1 s, the review printed its heading and returned 1.
- **No gain:** the limit buys nothing here. The diffs do not match the attribute patterns (fcsum2) and never took more than 7 s.

**Recommendation:** limit only `add`, in the same line. `timeout 0` means no limit:
```bash
local r=$1 t=0; [ "$2" != add ] || t=30; shift   # seconds, 0 is none; ...
... timeout --foreground "$t" git -C ...
```
Executed with this form: the same paused reader ended in "memory: kept.", and the 49-byte attributes case still ended in a discard after 31.2 s. The launcher stays at 1,186 lines.

#### 2. Folders are not counted, so a tree under both limits takes 40 s, and one the owner kept can become impossible to restore

**Severity:** Medium
**Location:** `it2/new.sh:905` (the size check), `:890` (restore in `memory_discard`)
**Move:** What's the size of N?
**Classification:** Macro / Cold, escalated because it delays the exit scan and can block the launch
**Confidence:** High for the times. Medium for reaching 30 s on the restore, which I derived.
**Baseline:** 40.4 s for one review with a discard: 5,000 files, 10,000 bytes, 85,000 folders
**Legibility-target:** for-author

The check reads `find "$r/tree" -type f -printf '%s\n'`, so folders and path lengths are free. The measured tree holds 10 KB of text, yet it made 272 MB of diff output and an 813 MB store.

The restore costs about 0.19 ms per folder against 0.05 ms for `git add`. A tree of about 155,000 folders or more would therefore stage in about 8 s and pass, but could not be restored within the draft's 30 s.

I ran that end state with the limit lowered to 10 s. The output was "the discard did not finish", `rc=1`, and an empty `tree/`. Any later discard would fail the same way. The owner has to have kept such a tree first, which is why this is not High.

**Recommendation:** count every entry, on the same line:
```bash
find "$r/tree" -mindepth 1 -printf '%y %s\n' | awk ... '$1 == "f" { s += $2 } END { exit (s > limit || NR > most) }'
```
- Executed (without `-mindepth 1`): 400 such files with 6,800 folders were refused in 0.4 s.
- `-mindepth 1` keeps the tree folder itself out of the count.
- Do not print the path in this line. A newline in a name could then add a negative size.
- The printed line and the guide should say "files and folders".
- With this in place, the slowest content I found takes about 11 s, apart from the attributes case at 31 s.

#### 3. The steps outside git have no limit and grow with the number of folders

**Severity:** Low
**Location:** `it2/new.sh:903` (`find`), `:889` (`mv`)
**Move:** Asymptotic behavior
**Classification:** Macro / Cold
**Confidence:** High
**Baseline:** 15.0 s to refuse and move aside 200,000 empty top-level folders plus one symlink
**Legibility-target:** for-author

- **Nested folders:** 200,000 empty ones took 4.3 s, of which `git add` was 1.4 s. They print nothing and stay, so every review pays this again.
- **Growth:** the cost is linear, and the session has to make each folder itself.
- **`cat -v` and `head`:** these are not a concern. 272 MB of zero bytes went through `cat -v` in 1.5 s.

**Recommendation:** finding 2's change is enough. Such a tree is then moved aside once and not walked again. A time limit on `find` or `mv` is not worth it, since a stopped `mv` leaves a half-moved tree.

#### 4. An ordinary review costs about 10 to 20 ms more

**Severity:** Informational
**Location:** `it2/new.sh:855-865`, `:905-908`
**Move:** Hidden multiplications
**Classification:** Micro / Cold
**Confidence:** High
**Baseline:** 7 ms on main for a review with no change (35 files, median of three rounds of 20)
**Legibility-target:** for-orchestrator-synthesis

| Launcher | no change | one note changed and kept |
|---|---|---|
| main | 7 ms | 29 ms |
| febb5ae9 | 13 ms | 31 ms |
| with the draft | 18 ms | 45 ms |

The draft's part is one more process (`timeout`) and one subshell (`compgen`) per git call. The owner will not notice it.

**Recommendation:** none.

#### 5. A keep no longer starts git's own cleanup of the store

**Severity:** Informational
**Location:** `it2/new.sh:926`
**Move:** Memory lifecycle
**Classification:** Micro / Cold
**Confidence:** High (executed)
**Baseline:** with `gc.auto` set to 1 and 600 loose objects added, a keep on main packed the store; with this branch 605 objects stayed loose
**Legibility-target:** for-author

`git commit` runs automatic maintenance; `commit-tree` with `update-ref` does not. Loose objects now stay for good. A normal keep adds about four small ones, so reaching git's own threshold (about 6,700) would take well over a thousand keeps. The discarded copies, which nothing deletes either, are the larger cost.

**Recommendation:** note it in the research doc. Do not add a `gc` call to the review.

#### 6. Nothing tells the owner that the time limit was the reason

**Severity:** Informational
**Location:** `it2/new.sh:907`
**Move:** Asymptotic behavior (what happens at the cliff)
**Classification:** Micro / Cold
**Confidence:** High
**Baseline:** 31.2 s of silence, then "memory: could not stage the tree; discarding it."
**Legibility-target:** for-author

The line is the same as for an unreadable file, and the guide's list of causes does not name a time limit.

**Recommendation:** add "or took longer than 30 seconds" to the guide's entry for that line. The launcher needs no change.

### The 30-second limit on `git add`, judged

- **Honest memory:** `add` took 0.01 to 0.02 s on 57 KB in 35 files, so a host would have to be over a thousand times slower to hit the limit. At the file limit (4,900 plain notes) it took 1.1 s, a margin of about 28.
- **When it does hit:** the notes are moved aside, not lost.
- **Conclusion:** 30 s is a sound value for `add`. On the diffs it has the cost in finding 1. On the restore it does harm, because a stopped restore blocks the launch. A kept tree has already passed `add` within 30 s, so its restore is finite without a limit. Measured ratios of restore to `add` were about 1/3 for attributes and 3.7 for folders; the second goes away with finding 2.

### Endorsements (evidence-gated)

- The 49-byte attributes case ends after 31 s in a discard and leaves no lock. [fact-check: claim 13 — Incorrect as documented; the draft's effect is measured in fcsum2, "Measured"]
- The tree-to-tree diffs do not spend time on the tree's attribute patterns. [fact-check: fcsum2, "Measured" — 10 ms]
- With `add` limited alone, no content under both limits (folders counted) holds the review longer than about a minute on this host. [unverified — submitted as claim]

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Limit on the diffs fails a review whose output is paused, or on a slow host | Medium | `new.sh:856,861,910-912` | High |
| 2 | Folders not counted: 40 s, and a kept tree may not restore | Medium | `new.sh:905,890` | High / Medium |
| 3 | `find` and `mv` unlimited, linear in folders | Low | `new.sh:903,889` | High |
| 4 | 10 to 20 ms more per ordinary review | Informational | `new.sh:855-865` | High |
| 5 | No automatic cleanup of the store | Informational | `new.sh:926` | High |
| 6 | The time limit is not named as a cause | Informational | `new.sh:907` | High |

### Overall Assessment

The posture is good and both Medium findings can be fixed in place. The most important change is to put the limit on `git add` alone. Applied to every call, it adds a new way for an honest review to fail and protects against nothing I could produce. Counting folders removes the slowest remaining tree and the one case where a restore could not finish. No further profiling is needed. A test each for a paused reader and for 5,001 folders would hold both fixes in place.

### Goal-Alignment Note

- **Success criterion restated:** a report in the skill's format in which each finding has a severity, location, measured cost and a fix without new launcher lines, and which says plainly where a severity is empty.
- **Answered:** content under both limits that takes long, the cost to an ordinary review, the drafted limit on slow hosts, the longest review, and the steps outside git. Nothing is Critical or High.
- **Out of scope:** a process still writing during the review (accepted in the threat model), growth of `discarded/`, and finding the attributes case again.
- **Escalate:** nothing for the owner. The orchestrator decides on findings 1 and 2.
- **Decisions I made:**
  - I treated the review as a cold path that blocks a step that matters.
  - I showed the failure effects by lowering the limit to 1 s and 10 s instead of loading the shared machine. The 155,000-folder figure is derived, not run.
  - My combined test launcher is `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/perf2/alt.sh`. It lacks `-mindepth 1`, and I did not run the bats suite on it.
  - No process of mine is still running, and the worktree was only read.

