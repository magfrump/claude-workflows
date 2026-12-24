- **Goal**: Make `scripts/override-log-prefilter.py` refuse a log line it did not read, and write the two records earlier units could not (brief `docs/working/briefs/2026-12-22-override-log-silent-skips.md`).
- **Problem framing**: The log reader drops input and still exits 0, which constraint H2 (`docs/constraints.md`: a cost-saving pre-step falls through to the full step) forbids. Considered and discarded: "clean the log's separators when a row is appended", because the log is append-only and its writers are agents and people, so the reader has to cope.
- **Project state**: One script fix, one skill clause and two records · standalone follow-up to the owner's Q-484 [2] (merge the pre-filter now, fix its gap later) · not blocked (cite: docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md)
- **Task status**: complete (reviewed in three passes; rubric `docs/reviews/code-review-rubric-2026-12-22-fix-override-log-silent-skips.md`)

## What exists

- `read_rows` in the script [observed]: finds `## Entries`, then the `| Date |` header, then takes each later line as a row. The old one read the file in text mode (which turns a lone `\r` into a newline), split it with `str.splitlines()` (which also splits at `\f`, `\v`, `\x1c`-`\x1e`, U+0085, U+2028 and U+2029), and skipped every line below the table header that started `|---`.
- Its only caller is Step 3.5 of `skills/code-review/SKILL.md`, which reads the log in full when the script exits non-zero [observed]. The overview paragraph near the top of that file named the script without that fallback (rubric row A2).
- `diff_facts` in the same script already splits the diff on `\n` only (rubric row R6 of the same rubric).
- The real log [observed, 2026-12-22]: 492,567 bytes, 1,099 rows, no `\r` and none of the other separators, one `|---` line after `## Entries`, directly under the table header.

## Invariants

- Exit 0 output for today's log does not change (criterion 4; measured below).
- Every refusal exits 2 with nothing on stdout and a stderr line starting `override-log-prefilter: ` (the suite's `refuses` helper).
- The script never writes the log (the golden case).

## Prior art

`diff_facts` (above) is the same fix on the diff side. This unit uses the same `split("\n")`.

## Gotchas

- Failure-pattern grep: FP-070, FP-120
  - Command: `grep -niE 'splitlines|separator|form-feed|carriage|override-log|unread' docs/failure-patterns.md`, plus the two IDs the script's header cites. FP-070 (a gate failed open on a missing sentinel) and FP-120 (an empty observation judged ok) are the general shape. No entry named `splitlines`, so this fix adds one, FP-215.
- Splitting on `\n` alone would have opened a new gap: a header separator line that also holds `\f| 2026-…` was split into two lines before and its row read, but would now be one line starting `|---` and be skipped. So the line under the header must hold nothing but `|`, `-`, `:` and spaces. The same gap stood above the table and on the header line (review pass 1, R1): any `|` between `## Entries` and the header now refuses, and the header line may hold only letters, spaces and `|`.
- `"…\r\n"` cannot be told from a row ending in a lone `\r`. Nothing but that `\r` is lost.

## Design choices

### What a CR LF log does (criterion 1): divergent design, Path A

Hard constraints: H2 (nothing unread at exit 0), H3 (hermetic test). Soft: S8 (small), and the pre-filter's own purpose (a refusal costs a read of about 490 KB).

| Option | H2 | Cost | Notes |
|---|---|---|---|
| A. Read CR LF as LF **(chosen)** | ✓ | one `replace` | What the old script did, through text mode. Line numbers still match `sed -n`. |
| B. Refuse a log holding any `\r` | ✓ | one check | A checkout with `core.autocrlf` would read the log in full on every pass, and it contradicts criterion 3's lone `\r` row, which is readable. |
| C. Keep each `\r` as part of its row | ✓ | none | `## Entries\r` no longer matches, so a CR LF log refuses with "no '## Entries' heading", a wrong reason. |
| D. Refuse mixed line ends, accept uniform CR LF | ✓ | a count and a branch | Guards against nothing: a mixed log loses no text under A. |

A dominates: it meets H2 at the least cost and keeps the old behaviour.

### One-line notes

- A header with no `|---|` line under it: refuse. The old script printed whatever line stood there as the separator, unlabelled. It is not the log's format, and a refusal only costs the full read.
- A row holding an in-row separator: print it whole, not refuse. It is one line of the file and dated, so it is readable. A line with a second date cell refuses: it would be judged as one row, by the first row's PR ref (review pass 2, A4). A row appended to a log with no final newline makes such a line, and the old script missed that one too. The check knows a second row by its `YYYY-MM-DD` cell, so a joined row whose date is missing or in another form still counts as part of the first (review pass 3, A7): two slips on one line, stated in the script's header.

## How the old code was shown to fail

The new bats cases were added first and run with `scripts/run-tests.sh test/scripts/override-log-prefilter.bats` while the script was still cd7435d0's. Each case builds its own scratch repository and log, so the old script touched nothing else. Cases 7 to 11 failed and the rest passed:

| Case | Old script |
|---|---|
| U+2028, form feed, lone `\r` before `\|---` text (three cases) | exit 0, the row printed cut at the separator and tagged `nopath` instead of `path` |
| line number of a later row | `L25` for the file's line 24 |
| a stray `\|---` line after the first row | exit 0, `8 of 12 rows`, the line's text nowhere |

That last case also holds two refusals of the line under the header, which the old run did not reach. The CR LF case passed on the old script too: it pins behaviour that is kept.

To repeat: `git show cd7435d0:scripts/override-log-prefilter.py`, copied over the script in a scratch clone at a30c6f42, whose suite is the one described here. At the branch tip more cases fail with it: the review passes reworded one message and added refusals.

## Output on the real log

Old and new script, run on the real log at cd7435d0 with `--range M^1...M^2 --branch <merged branch>`, byte-compared with `cmp`: identical on all five, every exit 0, stderr empty.

| Merge | Branch | Rows printed |
|---|---|---|
| 6977b1a4 | feat/git-exec-state-answer-filter | 547 of 1099 |
| 20ad388c | feat/override-log-prefilter | 391 of 1099 |
| 209ecfdb | fix/guard-taint-check-fail-closed | 109 of 1099 |
| 411fa72c | fix/critic-report-names | 184 of 1099 |
| 54f4eb4c | fix/auto-approve-narrowing | 91 of 1099 |

The real log does not make the new script refuse.

## The two records

- `docs/decisions/log.md` row 95. Checked against the code: `host_tool_files()` (`devcontainer-config/cc-isolated.sh`) lists both files; `GATE_CODE` (`scripts/lib/dev-cycle-read.sh`) matches both and did not at 6977b1a4's first parent; `scripts/lib/git-exec-state.sh` sources both. One claim is narrower than the brief's wording: `hooks/live-verify-gate.sh` asks for a `Host-tool-tested:` trailer, which may record `no` with what will run it, and exempts comment-only changes. The row says so.
- `docs/failure-patterns.md` FP-214, as drafted (the number was free here and on main), and FP-215 for this unit's own fix. It earns one because the same `splitlines()` mistake was made twice in one script (R6, then A1).

## Verification

- `scripts/confine-tests.sh --probe` exits 3; first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the evidence is `scripts/run-tests.sh` plus the lint.
- `scripts/health-check.sh` at the last review commit: exit 0, "All checks passed." (fast and slow suites). `scripts/hermeticity-lint --root .` exits 0.

## For the dev cycle

- The Roadmap Now items "fix the override-log pre-filter's silent skips (rubric A1, A2)" and "two records the merged units could not write" are done once this merges.
- The 2026-12-15 override-log row for A1 (`Defer`) has met its revisit trigger. It stays as written: the log is append-only.
- The installed skill runs the image's copy of the script, so the fix takes effect at the first release built after this merges. Today's image predates the pre-filter altogether, so until a release reviews read the log in full. If the release now pending (Q-495, the owner's install of the 2026-12-21 merges) is built before this merges, it carries the old copy; today's log triggers none of its gaps.

## Files read

Last verified: 2026-12-22
scripts/override-log-prefilter.py
test/scripts/override-log-prefilter.bats
skills/code-review/SKILL.md
docs/reviews/override-log.md
docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md
docs/working/research-2026-12-14-override-log-prefilter.md
docs/working/research-2026-12-15-guard-taint-check-fail-closed.md
docs/decisions/log.md
docs/failure-patterns.md
devcontainer-config/cc-isolated.sh
hooks/live-verify-gate.sh
scripts/lib/dev-cycle-read.sh
scripts/lib/git-exec-state.sh
