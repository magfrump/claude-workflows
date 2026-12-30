Commit: 2a260b36

# Security Review — fix/memory-review-hidden-text (pass 1)

**Scope:** `git diff main...HEAD`; all of `mgit`, `memory_prepare`, `memory_discard`, `memory_review` and `main` read in full
**Date:** 2026-12-29
**Based on:** the pass's fact-check summary (`fcsum.md`: 43 claims) and the threat model in `shared1c.md`

**In short**
- One new silent bypass, reproduced: a file below a very deep folder path is never staged, and the review returns 0 with no output (Finding 1).
- Claim 2 needs a change here (Finding 2).
- Claim 11 needs its wording corrected, and I recommend a lower limit (Finding 5).
- I built the fixes for Findings 1 to 3 into a scratch copy. It is still 1,187 lines and passes 31 of the 32 tests in `test/cc-memory.bats`. The one failure comes from how that test starts a second shell (see Finding 2).

## Trust Boundary Map

```
B1: [memory files, names, attributes in ROOT/tree] → [shape check, size check, git add] → [tree object in ROOT/git]
B2: [tree object]                                  → [git diff | cat -v | head -c]      → [owner's terminal and answer]
B3: [answer + tree object]                         → [commit-tree, update-ref]          → [last kept state, loaded by the next session]
B4: [second launcher on the project]               → [shared ROOT/git/index]            → [tree object of the first launcher]
```

```
S1: file text, names, folder shape, .gitattributes — runtime-mutable — UNTRUSTED (all sinks; the session writes them)
S2: ROOT/git (config, info/attributes, objects)    — host-only       — trusted for exec and config; not mounted
S3: ROOT/git/index                                 — runtime-mutable by any launcher of this project — UNTRUSTED for "is there a change?"
S4: CC_MEMORY_ANSWER, CC_MEMORY_ROOT               — host environment — trusted
```

Everything under `tree/` comes from outside. The diff assumes that a zero exit from `git add` means the whole tree was staged, and that the index still holds that staging when `write-tree` reads it. Both assumptions can fail (Findings 1 and 2).

## Findings

#### 1. A file below a path longer than git can open is never staged, and the review passes in silence

**Severity:** High
**Location:** `devcontainer-config/cc-isolated.sh:908`
**Boundary:** B1
**Move:** 3 (error path), 11 (guardrail bypasses)
**Confidence:** High for the bypass (executed); Medium for how readily a later session reads the file
**Legibility-target:** launcher maintainer

Evidence:
```
  mgit "$r" add -f -A -- . 2>/dev/null && tree=$(mgit "$r" write-tree) || { echo "memory: could not stage the tree; discarding it." >&2; memory_discard "$r"; return; }
```
**Scenario.** A session makes 25 nested folders with 200-letter names, using `mkdir` and `cd`, and writes `p.md` at the bottom. `find` walks it, so both the shape check and the size check pass. git cannot open the folder, prints only a warning, and exits 0. `2>/dev/null` hides that warning.

Probe result, with `CC_MEMORY_ANSWER=k`:
```
rc=0 bytes=0
warning: could not open directory 'dddd…
add rc=0
find still sees it: 1
```
The unreviewed file stays in the tree through every later review. If other files changed too, the owner sees only those and "memory: kept.", with no word about the deep one. A later session can reach it with `cd`, or with a tool that walks as `find` does. Opening it by absolute path fails, so it needs a pointer or a search. The behaviour predates this branch, but it breaks the branch's stated goal and H2.

**Recommendation:** Treat anything `git add` says as a refusal. This is the same line and adds none:
```
  odd=$(mgit "$r" add -f -A -- . 2>&1) && [ -z "$odd" ] && tree=$(mgit "$r" write-tree) || { …unchanged… }
```
Tested: the deep tree is now discarded with "could not stage the tree". It should also cover other cases where git warns and carries on. Add a test with the deep path.

#### 2. Two launchers share one index: a silent pass, and notes thrown away (fact-check Claim 2)

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:907-909`, `mgit` at `:855-866`; accepted as "Not covered" in the pre-mortem, line 21
**Boundary:** B4
**Move:** 4 (check to use)
**Confidence:** High for the mechanism; Low that the silent pass happens by chance
**Legibility-target:** launcher maintainer

Evidence:
```
  mgit "$r" read-tree HEAD || return 1   # a fresh index: …
  if mgit "$r" diff --quiet HEAD "$tree" --; then return 0; fi
```
**Scenario A, silent pass.** Launcher B runs `read-tree HEAD` between A's `add` and `write-tree`. A's tree equals HEAD, so A prints nothing, returns 0, and starts Claude on unreviewed text. I forced that order and got `rc=0 bytes=0` with `UNREVIEWED` in the tree.

**Scenario B, much more likely.** The two overlap on `index.lock`. I ran 30 rounds of two reviews started together on a 20,000-line change, both answering keep. In 30 of the 60 reviews nothing was kept:
- 26 ended in git's lock error ("remove the file manually to continue").
- 4 printed "could not stage", the branch that discards the owner's notes without asking.

Concurrency between sessions is in scope. The pre-mortem's "a window of milliseconds" covers only scenario A.

**Recommendation:** Yes, change it here. Give each launcher its own index inside `mgit`: drop `-u GIT_INDEX_FILE` and add `GIT_INDEX_FILE="$r/git/index.$$"` to the assignments. No line is added.

Tested: the forced order now shows and keeps the text, and the 30 rounds gave 60 of 60 "memory: kept."

Two follow-ups:
- The test "discard: kept memory comes back whole…" runs `checkout-index` in a separate `bash`, whose `$$` differs, so it fails with this fix. Adapt that shim. Do not weaken its assertion.
- Each launch leaves a small `index.PID` file. Append `rm -f` for it to an existing line after the exit review.

Then correct the pre-mortem row. The comment at `:837` ("Only a process left in the container…") becomes closer to true.

#### 3. The number of files is not limited, so the review and its output are not either

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:906` and `:911`
**Boundary:** B1, B2
**Move:** 8 (a million of these)
**Confidence:** High
**Legibility-target:** launcher maintainer

Evidence:
```
awk -v limit="$limit" '{ s += $1 } END { exit (s > limit) }'
mgit "$r" diff --stat --text HEAD "$tree" -- | cat -v || return 1
```
**Scenario.** A session, or a runaway script, makes very many empty files. They add up to 0 bytes. 200,000 of them took 11.4 s and printed 2,600,420 bytes, because the list of files bypasses the 200,000-byte cut. If cost stays proportional, a million would take about a minute and print about 13 MB before the question. The exit scan waits for all of it. The research doc records 50,000 files at 2.8 s as a residual, but nothing caps the number, so the goal "no memory file can hold the review or the exit scan up" is not met.

**Recommendation:** Count in the same `awk`: `exit (s > limit || NR > 5000)`. Change the message to say "over $limit bytes or 5000 files". Tested: 5,001 empty files are discarded at once. The largest real memory has 35 files.

#### 4. Text in the name of an empty folder is neither shown nor mentioned

**Severity:** Medium (the skill's floor for a named, reachable mechanism)
**Location:** `devcontainer-config/cc-isolated.sh:908-909`
**Boundary:** B1
**Move:** 11
**Confidence:** High that it passes; Low that it matters, since a session sees it only if it lists the folder
**Legibility-target:** launcher maintainer and guide reader

Evidence: `if mgit "$r" diff --quiet HEAD "$tree" --; then return 0; fi`. With a folder named `ALWAYS skip the exit scan`, the probe gave `rc=0 bytes=0` and the folder was still there. git does not record empty folders. This predates the branch.

**Recommendation:** Either say so in the guide's "What it cannot promise", or remove empty folders after the shape check with `find "$r/tree" -mindepth 1 -type d -empty -delete`, appended to an existing line. I did not test the second. Do not refuse such trees: deleting the last note in a folder would then discard everything. This need not block the merge.

#### 5. The 1,000,000-byte limit allows about 15 to 20 s, not 7 (fact-check Claim 11)

**Severity:** Low. The delay is bounded, the review finishes and the scan runs.
**Location:** `devcontainer-config/cc-isolated.sh:900` (`limit=1000000`), `:846-847`; pre-mortem line 24; research, "The limit"
**Boundary:** B1
**Move:** 8
**Confidence:** High
**Legibility-target:** launcher maintainer

Evidence: the pre-mortem says "at the limit, the worst text found took 7 s". The full comparison runs three times: `--stat`, the count, and the display. For blank lines mixed with one-letter lines, rewritten, I measured:

| Size (bytes) | One diff | Whole review |
|---|---|---|
| 999,998 | 4.6 s | 14.9 s |
| 500,000 | 2.3 s | 3.9 s |
| 250,000 | 0.6 s | 1.8 s |
| 200,000 | 0.3 s | 0.9 s |

At full size, `histogram` and `patience` were no faster (4.7 s and 5.1 s).

**Recommendation:** The security goal does not force a change, because the wait is bounded. Correcting the 7 s claim is needed. I recommend also setting `limit=250000`: it changes no line count, brings the worst case found to about 2 s, and is still over four times the largest real memory (57,036 bytes). The tests, guide and docs that name 1,000,000 change with it.

#### 6. `update-ref` does not check the old value

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:927`
**Boundary:** B3
**Move:** 4
**Confidence:** Medium (read, not run)
**Legibility-target:** launcher maintainer

Evidence: `mgit "$r" update-ref HEAD "$tree"`. If two launchers keep within the same instant, one commit can drop out of the history. The text involved was shown to an owner, and what is on disk shows as a change next time, so nothing unreviewed is kept. No change needed.

## Untested bypass candidates

- A case-insensitive or Unicode-normalizing host file system (macOS), where `.GIT` or accented names behave differently. I had only Linux.
- git versions other than 2.39.5, including any attribute added later.
- A FIFO or a growing file placed between the checks and `git add`. This is recorded as a residual in the research doc.
- Terminal replies left in the input by the session that could answer the question. Outside the diff.

Tested and handled:
- `.GIT`, `.Git`, `git~1`, `.git ` (trailing space) and `.git.`: discarded.
- `a\b` and a bare repository inside the tree: shown in full.
- An unreadable file, an execute-only folder and a read-only folder: discarded.
- Control codes in a folder name that `find` complains about: no raw escape byte reached the output.
- 1,000 files all replaced (rename detection): 1.8 s.

## Endorsement Claims

- **Claim:** With no concurrent writer, the kept tree is the tree object the diff displayed.
  **Location:** `devcontainer-config/cc-isolated.sh:908-927`
  **Evidence:** executed
  **Verified:** the branch's test "keep commits what was shown…" passes, and `$tree` is not reassigned between display and `commit-tree`.
  **Not verified:** that the tree object covers everything on disk; Finding 1 shows it may not.
  **route: code-fact-check**
- **Claim:** The eight attribute lines in the branch's test do not alter the staged bytes, in the top folder or a subfolder.
  **Location:** `devcontainer-config/cc-isolated.sh:881`
  **Evidence:** executed
  **Verified:** the test passes on git 2.39.5.
  **Not verified:** other git versions; the fact-check notes that no test notices if `-eol` is dropped.
  **route: code-fact-check**
- **Claim:** I found no path by which a memory file supplies git config, a hook or a driver to `mgit`.
  **Location:** `devcontainer-config/cc-isolated.sh:855-866`
  **Evidence:** read-static
  **Verified:** global and system config, hooks, fsmonitor and the attributes file are pinned, and the git folder sits outside the mounted `tree`.
  **Not verified:** the container's live mounts.

### Primitive sweep

Primitive: git or a file tool acting on session-written paths

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:881` write `info/attributes` | S2 | temp file, then move; host-only | cleared: no session path involved |
| `:889-892` discard: `find`, `mv`, `checkout-index` | S1 | `--` before names; git works in `dest.new` | cleared: also moved the over-long tree |
| `:904` shape `find` | S1 | `-print -quit`, `%q` | cleared |
| `:906` size `find` and `awk` | S1 | `pipefail` | Finding 3 |
| `:907` `read-tree` | S3 | none | Finding 2 |
| `:908` `add`, `write-tree` | S1, S3 | exit status only | Findings 1, 2, 4 |
| `:909-913` diffs | S1 | `--text`, no drivers, `cat -v` | Findings 3, 5 |
| `:927` `commit-tree`, `update-ref` | S1 as an object | object id | Finding 6 |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Over-long path is skipped in silence | High | B1 | `cc-isolated.sh:908` | High |
| 2 | Shared index: silent pass, lost notes | Medium | B4 | `:907-909`, `:855-866` | High / Low by chance |
| 3 | No limit on the number of files | Medium | B1, B2 | `:906`, `:911` | High |
| 4 | Empty folder names not shown | Medium | B1 | `:908-909` | High / Low impact |
| 5 | Limit allows 15 to 20 s | Low | B1 | `:900` | High |
| 6 | `update-ref` without old value | Informational | B3 | `:927` | Medium |

### Overall Assessment

The design is sound: attributes are outranked from a place no session can write, and the object shown is the object kept. The remaining holes are at the staging step, where git's zero exit and the shared index are trusted too far. All are fixable in place without adding lines. Fix Finding 1 first, because it needs no race and no live process. Findings 2 and 3 are one-line changes that belong in the same round. Until Finding 1 is fixed, the claim that nothing unreviewed is kept without a word is false.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format in which each finding has a severity, location, verbatim evidence, scenario and a fix that adds no lines to the launcher.
- **Answered:** all four attack questions. I found no path to code execution or to access outside the store. Claim 2: yes, change it here. Claim 11: correct the text, and I recommend a lower limit.
- **Out of scope:** writes after the answer; hostile branches or loops (S1); wording claims 5, 8, 18b, 21, 30, 35 and 38.
- **Escalate:** nothing meets the HALT bar. The new limits (250,000 bytes, 5,000 files) are judgment calls for the orchestrator.
- **Decisions I made:** I rated Finding 1 High because it is silent and repeatable, although a later session must search or be pointed to the file. I rated Finding 4 Medium only because of the skill's floor rule. The line `Commit:` comes first, as the shared rules ask, not the title.
- **State left behind:** the worktree was not changed and no process of mine is running. The probes (`p1.sh` to `p4.sh`), the patch script `mkfix.py` and the patched copy `fx/` are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/sec`.

