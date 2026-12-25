Commit: 2299e1f5

# Code Fact-Check Report (merged, 3 replicates)

**Scope:** `main...HEAD` of `feat/guard-refuse-by-mode` at 2299e1f5, its commit messages, and live text the change could make wrong
**Checked:** 2026-12-24
**Replicates:** `code-fact-check-report-r1-…`, `-r2-…` and `-r3-2026-12-24-guard-refuse-by-mode.md` (24, 24 and 23 claims)
**Merge rule:** claims about the same text form one cluster, and the most severe verdict stands. The replicates' reports hold the evidence and run records.
**Summary:** 20 clusters: 9 verified, 9 mostly accurate, 1 incorrect, 1 unverifiable. This file replaces the report of pass 1, which is in git history at 2299e1f5.

## Claims requiring attention

| # | Claim | Location | Verdict | r1 / r2 / r3 | Confidence | Mode | Scope | Legibility-target |
|---|---|---|---|---|---|---|---|---|
| 1 | "Size: 378 code lines against main": the command gives 390 | commit 1320fe61 | Incorrect (commit message only) | Incorrect 22 / Mostly 22 / Mostly 22 | High | executed | The count at that commit; both numbers are under 400 | for-author |
| 2 | "the guard's list of modes (ASK_MODES) needs fixing": not when the call names no mode | `hooks/guard-trusted-writes.py:337` | Mostly accurate | Mostly 9 / verified in 17 / Mostly 5 | High | executed | The remedy in the no-mode case; right for a renamed mode | for-author |
| 3 | "or stopped sending it: … `ASK_MODES` needs the new name" | research doc `:89` | Mostly accurate | Mostly 9 / Mostly 8 / Mostly 5 | High | static | The same slip in the research doc | for-author |
| 4 | "Bash on the same files, except settings": Bash on a repository's `skills/` or a project's memory file gets no answer; hook files are not named | `guides/sandbox-tool-map.md:45` | Mostly accurate | Mostly 16 / verified in 13 / Mostly 8 | High | executed | Which files are refused in `bypassPermissions` | for-author |
| 5 | "four guard test files …, and one new input field cost edits in all four": two different sets of four | research doc `:95` | Mostly accurate | Mostly 12 / Mostly 10 / Mostly 16 | High | static | Which files hold helpers and which were edited | for-author |
| 6 | "the 24 are refused, the rest the same": the 820 hard refusals gain a clause | research doc `:40` | Mostly accurate | — / Mostly 5 / noted in 14 | High | executed | The off-list cell for shell commands | for-author |
| 7 | "every file, tool and command through one mode of each kind": MultiEdit was not sent in an asking mode | `test/hooks/guard-ask-modes.bats:88` | Mostly accurate | verified in 20 / Mostly 19 / verified in 20 | High | static | The two file-tool cases | for-author |
| 8 | "SOFT stops a write only in a tainted session": also when the mark cannot be read | `hooks/guard-trusted-writes.py:656` | Mostly accurate | verified in 18 / verified in 16 / Mostly 7 | High | executed | When a soft class stops a write | for-author |
| 9 | "after the first switch … after the second": two sessions, one switch each, and no call before it on record | research doc `:54` | Mostly accurate | noted in 6 / — / Mostly 12 | Medium | static | What the saved output shows of switches | for-author |
| 10 | "to a memory file" gets no answer: true for `.claude/projects/*/memory/`, not for `.claude/memories/` | pre-mortem `:25` | Mostly accurate | verified in 2 / verified in 3 / Mostly 13 | High | executed | Shell writes in a marked session | for-author |
| 11 | "660 own payloads" and "reasons included": the saved output did not show either | commit 2299e1f5, research doc `:11` | Unverifiable | Unverifiable 4b, 23 / Unverifiable 23 / Unverifiable 23 | High | static | The saved record only; the property is cluster 12 | for-orchestrator-synthesis |

## Verified

| # | Claim | Replicates | Mode | Scope |
|---|---|---|---|---|
| 12 | Answers in the five listed modes are the same to the byte | r1 5, r2 18, r3 14 | executed | 1,496, 1,740 and 1,840 payloads of their own, 0 different |
| 13 | Off the list, or with no mode, every old ask is a refusal; odd mode values do not raise | r1 1, 8; r2 1, 17; r3 2 | executed | Writes the guard calls soft |
| 14 | Eight of eleven new cases fail on the old guard; 1, 6 and 7 pass | r1 7, r2 7, r3 17 | executed | Pass or fail for each case |
| 15 | The refusal texts are true for each reader, apart from cluster 2 | r1 19, r2 17, r3 6 | executed | Main and subagent, file tool and Bash, marked and unreadable |
| 16 | The bare-host guide's example answers as it says | r1 13, r2 11, r3 9 | executed | Temp home and mark folder |
| 17 | `auto` and `plan` can be dropped with no other code change, and the older tests still pass | r1 11, r2 9, r3 4 | executed | A scratch copy |
| 18 | The header's "Modes" part and the #39344 wording match the study | r1 14, 17; r2 12, 14, 15; r3 1, 3 | static | Agreement with the records, headless runs only |
| 19 | The live-check table matches the saved output, made with the reviewed file | r1 6, r2 6, r3 15 | static | The file's hash and each row |
| 20 | No other live text is made wrong | r1, r2 24, r3 21 | static | Searches for the guard, #39344 and the web mark |

## Submitted Claims

From `code-fact-check-submitted-claims-2026-12-24-guard-refuse-by-mode.md`, all submitted by security-reviewer.

| # | Claim | Verdict | Mode | Scope |
|---|---|---|---|---|
| 30a | The new guard answers at least as strictly as the old one, in any mode | Verified | executed | 2,136 cases through both guards; not unsampled payloads |
| 30b | Identical output in the five listed modes | Mostly accurate | executed | 985 of 990 pairs. The other five are one input nested 200,000 deep: both guards refuse it, and the text names a source line number that moved |
| 31 | Each soft write tried with an unlisted, missing or non-string mode gives a deny, marked or unreadable | Verified | executed | 600 cases; not files in the session's own scratch folder, which pass by design |
