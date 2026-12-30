Commit: 2a260b36

# Performance Review — fix/memory-review-hidden-text

**Scope:** `git diff main...HEAD`: `memory_review`, `memory_prepare`, `test/cc-memory.bats`
**Date:** 2026-12-29
**Based on:** shared1c.md and fcsum.md (43 claims; claims 4 and 11 matter here)

**Short answer:** 1,000,000 bytes is too high for the promise made. The worst text I found takes about 30 s, not 7 s or 20 s. Bytes are also the wrong guard for many files: 100,000 empty files took 236 s and passed the limit. Three edits to existing lines fix this and leave the launcher one line shorter (1,186):
1. Run the full diff once instead of twice.
2. Lower the limit to 500,000 bytes.
3. Cap the number of files in the same `awk`.

## Data Flow and Hot Paths

`memory_review` runs twice per launch, before Claude starts and after it exits. This is a cold path, but the owner waits on it and the exit scan runs only after it, so I escalate where the skill's hot-path gate allows. The largest real memory on record is 57,036 bytes in 35 files (research doc).

**Conditions:** git 2.39.5, 16 cores, a shared machine with load average 4 to 22. Wall times vary up to about 2x between runs, so I give CPU time where I have it.

**Where the time goes** (999,999 bytes, every line of a kept file rewritten, ms):

| Text | shape + size checks | read-tree + add | `--quiet` | `--stat` | one full diff |
|---|---|---|---|---|---|
| blank or `a` lines, 50/50 | 4 | 15 | 2 | 5,876 | 4,789 |
| two letters | 6 | 20 | 4 | 4,119 | 2,754 |
| 90 letters | 4 | 18 | 3 | 1,601 | 1,674 |
| lines 20 wide, two kinds | 3 | 9 | 2 | 106 | 108 |
| shuffled 5-digit lines | 4 | 17 | 2 | 371 | 380 |
| note-like prose | 4 | 15 | 3 | 12 | 12 |

Of the four diffs, `--quiet` is almost free. The other three (`--stat`, the count, the display) each repeat the whole comparison, and that is nearly all of the time.

## Findings

#### 1. The full diff is computed twice, once only to count its bytes

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:912-913`
**Move:** Count the hidden multiplications
**Classification:** Macro (whole comparison repeated) / Cold path that blocks the owner and the exit scan
**Confidence:** High
**Legibility-target:** launcher maintainer
**Baseline:** 28.3 s user CPU (30.2 s wall) for one review: 1,000,000 bytes, 60% blank lines and the rest one of three letters, rewritten (my run, real `memory_review`)

Evidence:
```
  total=$(mgit "$r" "${d[@]}" "$tree" -- | cat -v | wc -c) || return 1
  mgit "$r" "${d[@]}" "$tree" -- | cat -v | { head -c "$max" && cat >/dev/null; } || return 1   # cat: an unread pipe ends in 141
```
One pass can show the first 200,000 bytes and count the rest. On that text it cut CPU from 28.3 s to 18.9 s, and at 500,000 bytes from 7.3 s to 4.7 s.

**Recommendation:** Replace both lines with one:
```
  { total=$(mgit "$r" "${d[@]}" "$tree" -- | cat -v | { head -c "$max" >&3 && wc -c; }) || return 1; } 3>&1   # head shows the start, wc counts the rest
```
`total` now means "bytes not shown", so line 915 becomes:
```
  [ "$total" -eq 0 ] || echo "memory: this change is too long to show in full: the last $total of its $((max + total)) bytes are not shown above. The files are in …
```

- **Output check:** identical (checksum, after removing scratch paths and the discard timestamp) in 12 discard cases: new, changed, multi-file, empty and cut changes, including just below and just above 200,000 bytes. The large rewrites answered `k` also matched. Output went to a file; I did not try a real terminal.
- **Behaviour change:** if git fails midway, part of the diff may already be on screen before "did not finish". Today the count fails first and nothing is shown.
- **Tests to change:** two tests assume two full diffs.
  - "keep commits what was shown…": drop the `counted` guard. It then passes.
  - "launch: … any step of the review fails": drop the `k:shown` row. It then passes.

#### 2. 1,000,000 bytes allows about 30 s and sits above a jump in git's cost

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:900` (also the comment at 846-847)
**Move:** Check the asymptotic behavior
**Classification:** Macro (comparison cost against line count) / Cold path that blocks the owner and the exit scan
**Confidence:** High on the times; Medium on the cause of the jump
**Legibility-target:** launcher maintainer, and readers of the research doc's limit table
**Baseline:** 30.2 s wall at 1,000,000 bytes against 7.4 s at 500,000, same text and launcher (my run)

Evidence:
```
max=200000 limit=1000000 d=(diff --text --no-textconv --no-ext-diff HEAD)
#     its content), a FIFO, device or unlistable folder, or more text than git can
#     compare in seconds: "keep" is impossible and the tree is discarded.
```

Wall seconds, new launcher as it is → with finding 1 applied:

| Text, rewritten | 1,000,000 bytes | 500,000 bytes |
|---|---|---|
| 60% blank, three letters | 30.2 → 20.4 | 7.4 → 4.8 |
| 40% blank, one letter | 23.5 → 17.0 | 6.9 → 5.5 |
| 50% blank, one letter | 15.5 to 29.6 → 10.9 to 19.1 | 4.0 to 6.0 → 3.1 to 3.3 |
| 70% blank, one letter | 12.6 → 8.1 | 7.1 → 4.0 |

For the 50% text, 700,000 bytes took 5.6 to 6.7 s and 850,000 took 13.8 to 21.3 s. The jump falls near 2^20 lines, old and new files together: at 520,000 two-letter lines a side `--stat` took 4.4 s, at 530,000 it took 9.3 s. My reading, from memory of git's diff code and not checked against source, is that its search budget doubles there. A 500,000-byte tree and a kept state under the same limit hold at most 1,000,000 lines together, so they stay below it.

**Recommendation:** Set `limit=500000`. That is still almost nine times the largest known memory, and with finding 1 the worst text I found takes about 5 s. Also needed:
- The two "long change" tests use a file of about 700 KB (`seq … 1 40000`, lines 216 and 412) and fail at this limit. Shorten them, keeping them over 200,000 bytes.
- Update the size test, the guide's quoted line, and the pre-mortem and research figures ("7 s").

If you keep 1,000,000, correct "in seconds" and "7 s" to "up to about 30 s", or about 20 s with finding 1. I do not recommend another diff algorithm: it can change what ordinary changes print.

#### 3. The limit ignores the number of files, and replacing many kept files is quadratic

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:906`
**Move:** Ask "what's the size of N?"
**Classification:** Macro (quadratic, no bound on N) / Cold path that blocks the owner and the exit scan
**Confidence:** High on the times; Medium on the cause
**Legibility-target:** launcher maintainer, and the "Very many files" note in the research doc
**Baseline:** 235.8 s wall (222 s user CPU) when 100,000 kept empty files are replaced by 100,000 others (my run)

Evidence:
```
awk -v limit="$limit" '{ s += $1 } END { exit (s > limit) }'
```

| Empty files | New, nothing kept | All kept files replaced by new names |
|---|---|---|
| 5,000 | 0.3 s | 1.3 s |
| 20,000 | not run | 12.4 s |
| 50,000 | 2.8 s | 47.6 s (27.2 s on a quieter machine, answered discard) |
| 100,000 | not run | 235.8 s |
| 200,000 | 11.7 s | not run |

The likely cause is rename detection pairing deleted and added files with the same content. The research doc records only the cheap case ("50,000 empty files took 2.8 s"). The slow case needs the owner to have kept a very large set first, which keeps this from High. The file list is also outside the 200,000-byte cut: 50,000 new files print 57,253 lines.

**Recommendation:** Count files in the same `awk`, with no new line: `END { exit (s > limit || NR > 5000) }`, and say "over $limit bytes or 5000 files" in the message. With the cap, the 50,000-file case was discarded in 7.1 s under load, most of it moving and restoring files. At exactly 5,000 files the review took 0.9 s and its output was unchanged. Add one test, one line in the guide, and correct the research and pre-mortem rows.

`--no-renames` would also avoid the pairing, but it changes how an ordinary moved file is shown, so I advise against it. Empty folders are not counted by this `find`, and I did not time a tree of very many of them.

#### 4. The new `find | awk` and the new tests are cheap

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:906`; `test/cc-memory.bats:417-509, 518-523`
**Move:** Count the hidden multiplications
**Classification:** Micro / Cold path
**Confidence:** High
**Legibility-target:** launcher maintainer
**Baseline:** 0.196 s for `find | awk` over 200,000 files; 2 to 5 ms in the single-file runs (my run)

Evidence:
```
find "$r/tree" -type f -printf '%s\n' | awk -v limit="$limit"
```
The whole test file (32 tests) took 20.5 s and 17.0 s in two runs on the loaded machine; all passed. The seven new tests add about 4.0 s, the slowest being the attribute test at 1.56 s (16 reviews). The slowest test in the launch group is the extended "any step of the review fails" at 2.08 s.

**Recommendation:** None needed.

## Endorsements

- The size check runs before any git command reads the tree, so a sparse file's size does not reach git. `[read: devcontainer-config/cc-isolated.sh:904-908]`
- For ordinary notes the review's cost is negligible: 1 MB of rewritten prose took 12 ms per diff here. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Full diff computed twice | Medium | `cc-isolated.sh:912-913` | High |
| 2 | Limit allows about 30 s | Medium | `cc-isolated.sh:900` | High (cause: Medium) |
| 3 | File count unbounded, quadratic on replacement | Medium | `cc-isolated.sh:906` | High (cause: Medium) |
| 4 | `find \| awk` and tests are cheap | Informational | `cc-isolated.sh:906` | High |

## Overall Assessment

The design is sound: a cheap measurement before git, then one fixed tree object. Ordinary changes finish in a fraction of a second. The gaps are in the bound, and all are fixable in place. Finding 3 matters most for "no memory file can hold the review up", because it is the only case I found that runs for minutes. Findings 1 and 2 together bring the worst text from about 30 s to about 5 s.

I ran the three edits in a scratch copy of the repo. All tests passed except those that encode the old shape:
- The two tests in finding 1 pass once adapted. For "keep commits…" that includes changing its `rm` of the `counted` file to `rm -f`.
- The two "long change" tests fail at 500,000 and pass at 1,000,000 with the other two edits in place. I did not shorten their input and re-run them at 500,000.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format in which each finding has a severity, a location, verbatim evidence, a measurement and a fix that fits a launcher that must not grow.
- **Answered:** whether the limit is right (no); where the time goes; cheap changes that keep ordinary output the same; `find | awk`; test run time; very many files.
- **Out of scope:** security of the review, the second-launcher index race (claim 2), wording of the guide.
- **Escalate:** the limit and the file cap are the author's choice. 500,000 bytes and 5,000 files are my recommendations; the measurements support any lower value too. Findings 2 and 3 also make figures in the research doc and the pre-mortem out of date.
- **Decisions I made:** rated findings 1 to 3 Medium although the path is cold, because the owner and the exit scan wait on it. Timed on a loaded machine and reported the spread. Nothing in the worktree was changed, and none of my processes is still running. Scripts and results are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/perf` (`once.sh` is the launcher with only finding 1 applied; `run3.txt` holds the last timings).

