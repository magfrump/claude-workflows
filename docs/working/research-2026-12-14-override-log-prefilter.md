- **Goal**: Stop `code-review` from reading `docs/reviews/override-log.md` whole on every run: a script prints the rows that bear on the diff, and Step 3.5 reads those (brief `docs/working/briefs/2026-12-14-override-log-prefilter.md`, triage item A6).
- **Problem framing**: A cost cut inside the review pipeline, so the question is which rows Step 3.5's three match rules could ever reach, not which rows are recent or loud. Considered and discarded: "archive or split the log" (out of scope, and it rewrites an append-only record); "keep the last N days" (drops old rows that still match, see the recall check).
- **Project state**: Default branch at ec055635; the log is 469,397 bytes, 1,052 rows, read whole at `skills/code-review/SKILL.md:173` (cite: ec055635 | feat/override-log-prefilter | docs/reviews/override-log.md).
- **Task status**: Implemented and measured. The review-fix loop passed its three-iteration cap and was escalated; the owner's answer (Q-463: [1], one more pass, then merge if clean) granted iteration 5, the final confirming pass. Its one remaining gap (rubric A1) the owner deferred to a follow-up unit (Q-484: [2], merge now).

## Criterion 1: the roadmap's token-saving Ideas

`docs/roadmap.md` (search "token") holds this item itself (line 54, filed 2026-12-14 from triage A6) and eight token-saving Ideas filed 2026-12-09 (lines 142-149; the roadmap's intro line says seven). None covers the override-log read:

- "Check whether the fix discipline cut review passes": a research read of past rubrics. No overlap.
- "Gate the core critics on what a loop pass's scope touches" and "A docs-only panel for docs-only scopes": both edit the "Core critics" part of `skills/code-review/SKILL.md`, Stage 2's critic selection. This unit edits Step 3.5. They touch different sections and compose: fewer critics per pass, fewer log rows per pass. No conflict, though a branch carrying either would merge text near this one only if it also rewrote Step 3.5.
- "Split `skills/dev-cycle/SKILL.md`", "Brainstorm only when Next is short", "Trim the global instructions", "Shorten build briefs", "Fresh context per `/loop` iteration": other files. No overlap.

So the brief proceeds; no blocked marker.

## What exists

- `skills/code-review/SKILL.md` Step 3.5 (was line 173): "Read `docs/reviews/override-log.md` in full", then three match rules in order: location (file in the diff, line within ±20 of a hunk), category (critic category overlaps and "a file in the same subsystem is touched"), substantive (same claim, e.g. a function that moved). Line 73 and the Important Reminders bullet restate "read on every run".
- `skills/code-review/references/override-log.md`: capture format; `Accepted-immutable` rows are machine-written during a run and Step 3.5 treats them like a settled Won't-Fix. Unchanged by this unit.
- `skills/code-review/references/rubric.md`: the rubric template's `## ↩️ Considered Overrides` section, with the "No prior overrides matched this diff." sentinel.
- The log: 1,052 dated rows after `## Entries`, one table with no blank lines; not strictly reverse-chronological (2026-11-26 rows at the top, 2026-12-09 at the bottom). 16 rows have more than six cells because a cell holds a `|` (11 escaped, 5 bare); only the PR ref (cell 2) is read by column. Three rows hold no path-like token at all; 405 more name no path outside their PR ref (a branch name such as `review/q086`).

## Invariants

- The log stays append-only and is never written by the pre-filter (bats case "golden: each rule keeps its row and drops the rest; the log is unchanged").
- `Accepted-immutable` rows keep working: they name the branch under review (PR ref) and the commit whose message they record, and the `branch` and `commit` rules print every row that names either. A run still appends them as before; Step 3.5's append text is unchanged (`test/skills/code-review-assurance-contract.bats:235` still passes).
- Both deliverables still cite matching rows or the sentinel (`test/skills/code-review-format.bats`).
- H2 (fail closed, a cost-saving pre-step falls through to the full step): every refusal exits 2 with a stderr line naming the gap, a crash exits 1, and on either Step 3.5 reads the log whole and says so in the rubric's `Scan:` line.

## Prior art

- `scripts/canon-instance.py` and its bats suite: the git-fixture pattern the new suite copies.
- Step 3 of the same skill ("Surface prior review findings") already intersects review reports with the changed-file list: the same idea, done in prose.

## Divergent design

### What to filter on (3+ options: Path A)

Seeds: S7 (a cut in the review pipeline is recall-neutral by construction or gated on a measured recall check), H2 (fall through to the full step), H3 (hermetic tests), S3/S4 (one script, tested), S8 (small, stdlib).

| Option | Recall against Step 3.5's rules | Size (median share of log, 14 diffs) | Verdict |
|---|---|---|---|
| A. Date window (last N days) | Fails: 16 of the 31 citations below are rows from September or October | depends on N | Out (S7) |
| B. Changed paths only (exact or trailing-part match) | Misses the category rule's "same subsystem" and the substantive rule; in the recall check, 8 of 31 citations were reached only by the other rules | about 15% | Out (S7) |
| C. Category keywords | No mechanical category field in the log; a keyword guess is a judgment | unknown | Out (H4 spirit, S7) |
| D. Mix of mechanical rules, full rows (chosen) | 30 of 31 cited rows; the miss was marked "Not applicable" by its own review | 33.5% | In |
| E. D, but rows reached only by the weak rules (subsystem, mention) printed as a truncated index the model expands by line number | Cited rows still listed, but whether the model expands them is a judgment no hermetic test can measure | an estimated 20-25% | Not chosen: unmeasurable recall, and an extra read per expanded row |

D dominates: it is the only option that keeps the measured recall and needs no live run to check (H3). E is the follow-up if the 33% read is still too much; it needs a live recall check first.

Rules in D, each a superset step for one of Step 3.5's rules (the script header lists them; the model still applies the ±20-line and category judgments to what is printed):

- `path`: the row names a changed file, a trailing part of its path, or a directory holding it (location rule).
- `subsystem`: the row names a file in a changed file's directory (category rule's "same subsystem"); files directly in `docs/working/`, `docs/working/briefs/` and `docs/reviews/` are left out because every unit adds its own record there (deeper folders still count, which only adds rows).
- `mention`: the row names a path that a changed line names (substantive rule, for design docs and briefs that discuss code they do not change; the `answers-2026-09-20` rows in the 2026-12-03 design review were reached only this way). Changed lines under `docs/reviews/` are left out: rubrics and the log itself cite every path.
- `ident`: the row names a function defined on a changed line or a name in a hunk header (git's default rule: the nearest line above the hunk that starts with a letter, `_` or `$`, often but not always the enclosing function; this repo sets no diff driver) or a snake_case or SCREAMING_CASE word on a changed code line (substantive rule's "function moved" example). Plain lowercase words are dropped: `land`, `check` and `names` are function names here too, and each matched 36 to 116 rows.
- `branch` and `commit`: overrides from earlier passes of the same loop, and `Accepted-immutable` rows about this branch's commits.
- `nopath`: a row with no path-like token at all (3 rows) is always printed. A row whose only path-like token is its PR ref (405 rows, 158 KB) is not: printing those always would add about a third of the log to every run. They are reached by `branch`, `commit`, `ident`, `mention` or (for a PR ref directly under a changed file's directory, such as `docs/relax-referenced-prose-stops`) `subsystem`, and otherwise only a full read would show them. Pass 1's fact-check found this gap (the rule first claimed to cover every row that names no file); the recall check below is the evidence that it costs little, and it is the open question at the end of this doc.

### Other choices (one line each)

- Interface: `--range` and the script runs `git diff` and `git rev-list` itself, over a piped diff, because commits for the `commit` rule need the range anyway and the call is one line in the skill. Scopes that are not a git range (`--files`, `--staged`, `--pr`) read in full.
- Output: verbatim rows prefixed `L<line> <rules>`, so a rubric can cite the log line and see why each row was printed.
- An empty diff exits 2, not "0 rows": a filter that saw no input must not report "no overrides matched" (FP-070, FP-120).
- A table line above the header, or a line after it that is neither blank, a dated row nor a `|---` line, exits 2: a format change falls through to the full read rather than dropping rows silently. Non-table lines above the header (the log's `<!-- ... -->` comment) are skipped. Gap closed 2026-12-22 (found in the final pass of 2026-12-15, rubric A1; `docs/working/research-2026-12-22-override-log-silent-skips.md`): any line after the header that started `|---` was skipped as a separator, and the log was split with `splitlines()`, so such a line, or a row tail after an in-row U+2028, \f or \r that started `|---`, was not read while the run exited 0.

## Measurement (criterion 4)

Output size against the full log, today's log (469,397 bytes, 1,052 rows):

| Diff | Rows printed | Bytes printed | Share of log |
|---|---|---|---|
| `feat/first-open-wiring` (merge 29eb7c4b, 19 paths) | 184 | 96,032 | 20.5% |
| `test/q429-flake-git-config-gaps` (merge 7cbad4ec, 17 paths) | 108 | 52,866 | 11.3% |
| `feat/first-open-host-tool` (merge 7c60c192, 66 paths) | 262 | 133,965 | 28.5% |
| this branch at 7f10210e (5 paths; this doc's own path mentions drive most rows) | 326 | 162,531 | 34.6% |

Over the 14 reviews of the recall check (each with the log as its branch left it): median 33.5%, mean 31.2%, range 11.3% to 51.9%. At about 117k tokens for the whole log, a run reads about 39k at the median, saving about 78k tokens per pass. The largest outputs come from diffs to the most-reviewed files (the c62c12bc diff, 11 paths including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`: 259 rows tagged `path`), where the rows are real location candidates.

## Recall check (S7)

Fourteen December 2026 rubrics whose `Considered Overrides` section cites rows. For each, the script ran on the merged branch's range (`<merge>^1...<merge>^2`) with the log as the branch left it, and each cited row was looked for by PR ref and a keyword from the citation. 31 citations, all counted:

- 30 printed. Eight of them only by `mention`, `ident` or `subsystem` (and some rows inside two group citations), which is why B is out.
- 1 not printed: `feat/run-tests-jobs` 2026-09-30 (install.sh's `/proc` scan), which the 2026-12-08 test-run-resume rubric listed and marked "Not applicable".
- The 2026-12-09 first-open-wiring citation "C15" was first missed by the keyword search; the final review found its row (`override-log.md:1122`, PR ref `feat/first-open-host-tool`, "rubric C15"), which the script prints on 29eb7c4b by `path` and `mention`.

Scratch inputs (cases list, outputs) were in the session scratchpad and were not kept, so the tallies cannot be re-checked from this doc alone; redoing the check means collecting the December rubrics' `Considered Overrides` citations again (rubric C6, deferred with an override-log row). This is a check on rows past reviews cited, not on rows they should have cited and did not; a row no review cited is not evidence either way.

## Gotchas

- Failure-pattern grep: FP-039, FP-070, FP-120
- Failure-pattern skip: the fix commits repeat known patterns: unread input reported as no match (FP-070/FP-120: changed paths the patch parse missed, diff config that hid the prefixes or marked files binary, a content line read as a file header, a table line above the header, a form feed or stray `\r` that split a changed line), and a rule narrower than its description (nopath), which is a documentation fix.
- Follow-up, not done here (pass-2 performance review, `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md`): over the last 40 merges the output median is 25.6% of the log, and most of it comes from `mention` reading paths out of changed lines under `docs/working/` and in `docs/roadmap.md`. Dropping that `mention` input alone would bring the median to 6.7% (the performance review's counterfactual; its filter is not committed), but it drops rows the recall check has not been re-run on (S7), so it waits for a recall re-check. The same review's separate finding, that bare file names (`SKILL.md`) and directory tokens such as `docs/` match nearly every diff, waits on the same re-check.
- The installed skill reaches the script at `~/.claude/scripts/` (a link to the root-owned `/opt/claude-workflows/scripts`), so the saving starts only once an image built after this merge is installed; until then the missing file exits non-zero and Step 3.5 reads the log in full.
- FP-039 (a missing helper was swallowed and tempted a made-up fallback): Step 3.5 names the fallback exactly (read in full) and the rubric's `Scan:` line records it, so a failed script cannot pass as a clean scan.
- FP-070 (a gate failed open and recorded a skip) and FP-120 (an empty observation judged OK): an empty diff, an unreadable log or an undated line in the table exits 2, never "0 rows" (a line starting `|---` after the header was an exception until 2026-12-22: the closed gap above).
- `git diff A...B` and `git rev-list A...B` differ: rev-list needs `--right-only`, or it lists the base side's commits too.
- `workflows/review-fix-loop.md` ("Re-flagged settled decisions") described the skill as reading the log "in full"; iteration 5 drops those two words.
- The fix loop's own scan of new findings against the log (`workflows/review-fix-loop.md`, the same section, and pr-prep step 3b) is a separate read this unit does not change.
- Declined findings from iterations 1 to 4 had no override-log rows; iteration 5 appends them, twelve rows dated 2026-12-14.
- The default `git diff` hunk header names a function only when the hunk starts below its definition line; a definition inside the context lines is seen only if that line changed.

## Open question: rows that name only their branch

Shown to the owner inside Q-463's entry (the cap escalation), which said the tentative pick stands unless they say otherwise; the answer, `Q-463: [1]`, chose among the cap options and did not change it.

The pre-filter never prints a row whose only path-like text is its PR ref unless another rule ties it to the diff (the branch under review, a commit in the range, a changed name, a path a changed line names, or a changed file's directory). 405 of today's 1,052 rows are like that (about 145 mention a fact-check and 48 a commit message, with overlap; many are ordinary Consider-tier findings). A full read showed them to Step 3.5's "substantive match" rule; the pre-filter does not. Tentative pick: [1], because the recall check (30 of 31 cited rows printed, none of the 30 by `nopath`) is the only measurement there is, and [2] gives back about half the saving.

| Option | What it means | Cost | If it's wrong |
|---|---|---|---|
| **[1] Leave them out (pick)** | As built; the script header names the gap | none | a substantive match on an old commit-message row is not seen |
| **[2] Always print them** | `nopath` covers rows with no path outside the PR ref | about 158 KB (40k tokens) more per run | the saving falls from about two thirds to about a third |
| **[3] Print a short index of them** | date, PR ref and the first ~100 characters of each | about 50 KB more per run, and a read per row the model expands | the model may not expand a row it should |

## Final pass (iteration 5, 2026-12-15)

The final confirming pass (k=3 fact-check, security, performance, API-consistency and tech-debt critics, at aa3530c3) found no red. R6's fix holds against every diff shape probed. One gap remains, on the log side (rubric A1 of `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md`): `read_rows` skips any line after the table header that starts `|---` and splits the log with `splitlines()`, so such a line's text is unread while the run exits 0. No line of today's log triggers it. The owner's bound (Q-463 [1], five iterations) is spent, so the script is unchanged and the question goes to the owner:

| Option | What it means | Cost | If it's wrong |
|---|---|---|---|
| **[1] Sixth iteration for A1** | split the log on `\n`, accept `\|---` only directly after the header, add a bats case, one more confirming pass | a one-line answer and one more review pass | the next pass finds another shape and asks again |
| **[2] Merge now, A1 to a follow-up unit** | merge with A1 deferred under a revisit trigger; the cycle writes a brief for the fix | a one-line answer | a malformed log line drops its row with exit 0 until the follow-up lands (none exists today) |
| **[3] Merge with an unreviewed fix** | make the 4-line fix and merge without another pass | a one-line answer | the fix ships with no review, as R6 nearly did |

Tentative pick: [1]. Tiebreaker: H2 (fail closed) is a hard constraint and the fix is about four lines; nothing is lost by waiting, as the saving starts only once an image ships the script.

Owner's answer (Q-484, `docs/human-author/answers-12-15-26.txt:33`): [2]. Dispatch 4 made no code change: rubric A1 is now `Deferred`, with an override-log row (2026-12-15, rubric A1) that records the fix and its revisit trigger, and the cycle writes the follow-up brief. Until that unit lands, a log line after the header that starts `|---`, or a row cut at a stray Unicode line separator, is unread with exit 0. No line in today's log does this.

## Files read

Last verified: 2026-12-15
skills/code-review/SKILL.md
skills/code-review/references/override-log.md
skills/code-review/references/rubric.md
docs/reviews/override-log.md
docs/reviews/code-review-rubric-2026-12-*.md
docs/roadmap.md
docs/working/triage-2026-12-14-duet-audits.md
docs/constraints.md
docs/failure-patterns.md
workflows/research-plan-implement.md
workflows/pr-prep.md
scripts/canon-instance.py
test/scripts/canon-instance.bats
test/skills/code-review-format.bats
test/skills/code-review-format-contract.bats
test/skills/code-review-assurance-contract.bats
test/lib/hermetic-env.bash
scripts/hermeticity-lint
hooks/live-verify-gate.sh
