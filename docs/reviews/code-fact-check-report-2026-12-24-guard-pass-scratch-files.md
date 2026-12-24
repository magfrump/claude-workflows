Commit: 3dd981f9

# Code Fact-Check Report (merged, confirming pass)

**Scope:** `git diff main...HEAD` and the commit messages, `feat/guard-pass-scratch-files` | **Checked:** 2026-12-24
**Runs:** three independent runs on one commit, in full in `code-fact-check-report-r1-…`, `-r2-…` and `-r3-2026-12-24-guard-pass-scratch-files.md`. Pass 1's single run is this file at commit 1ae34828.
**Summary:** 0 claims about what the guard decides were refuted in any run. 1 Incorrect and 1 Stale, both sentences of the research doc.

A cluster takes its strictest verdict, except 11 and 12: there run 1 could not settle the claim and the evidence of a later run did. "r1 31" is claim 31 of run 1.

## Clusters where a run found something

| # | Claim | r1 | r2 | r3 | Merged |
|---|---|---|---|---|---|
| 1 | Research doc: "refuses it first in that mode", on the job folder in the live run | not raised (17 Verified) | 11b Incorrect | 25b Incorrect | Incorrect (doc only) |
| 2 | Research doc: every path is tried with all three tools and both callers | 16b Stale | 10b Stale | 23b Stale | Stale |
| 3 | Refusal and tool map: a command naming a path below a bare `skills`, `memories`, `commands` or `agents` folder can be refused | 22 Mostly accurate | 16 Mostly accurate | 4 Verified | Mostly accurate |
| 4 | Header: "Anything that cannot be read keeps the ask" (a file with no read permission passes) | 14 Mostly accurate | 20 Verified | 7 Verified | Mostly accurate |
| 5 | README and bare-host guide: which links are excepted | 1 Mostly accurate | 14 Mostly accurate | 1, 2 Verified | Mostly accurate |
| 6 | Research doc: "nothing else changed" (120 answers did, all in the two folders) | 8 Verified | 6 Verified | 17 Mostly accurate | Mostly accurate |
| 7 | Pre-mortem: doubled slashes are folded (a leading `//` asks) | 3 Verified | 4 Verified | 15 Mostly accurate | Mostly accurate |
| 8 | Pre-mortem: the threat model comes from constraint S1 (its web-text half is the guard's own purpose line) | — | 3 Mostly accurate | — | Mostly accurate |
| 9 | Test title: `CLAUDE_JOB_DIR` "unset" (the case sends an empty value) | 27 Verified | 28 Mostly accurate | 12 Verified | Mostly accurate |
| 10 | Commit 1ae34828: the texts "now give the same limits" | 29b Mostly accurate | not judged | 30 Mostly accurate | Mostly accurate |
| 11 | The 2.1.358 program names both folder layouts | 11 Unverifiable | 7 Verified (quotes the text) | 18 Verified (quotes the text) | Verified |
| 12 | Commit 1ae34828: a soft write costs 4 to 8 ms more in an unmarked session | 30 Unverifiable (7 to 11 ms under load) | not measured | 31 Verified (5 to 8 ms) | Verified, on a loaded machine |

## Verified in all three runs, by running it

- The guard header's "Scratch" paragraph, except cluster 4, and the docstrings of `_scratch_roots`, `_under_worktree` and `_in_own_scratch`.
- The folder rule: about 1,690 recorded paths match since 2.1.336, and one session does not. The older layout: 1,254 records, 2.1.331 to 2.1.335.
- The replay: 120 answers change, all ask to no opinion and all in the two folders; the 37 real stops pass; 108 asks stay; no shell command changes.
- The tests: 24 pass on the new guard; cases 1 to 7 and 18 fail on the old one.
- The live runs, and that a hook's ask does not hold below `.claude/` in `bypassPermissions` mode with the old guard either.
- The pre-mortem's "Yes" rows, and git's refusal to put a worktree in a folder that is not empty.
