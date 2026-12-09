# Research: `questions.sh counts` skips an inconsistent entry's wait

Brief: `docs/working/briefs/2026-12-09-counts-skips-inconsistent-entry.md` (at 92e1dc6c). Branch: `fix/counts-skips-inconsistent-entry`. Build loop dispatch 1.

## What the code does

`cmd_counts` in `scripts/questions.sh` walks every entry of the live and archive files once (a duplicate ID dies first, so each entry is visited once). For an answered, dated, in-window entry with an owner route it adds 1 to `ans[class]`, computes `wait = days_between(Opened, answer date)`, then `die`d when the wait was negative. The answer date is the earliest author date (`%as`, the author's own offset) of a commit adding the heading to the archive; `Opened:` is hand-written. Q-416 was filed at 2026-12-02 16:47 -0800 (commit 2617b060) by a dev-cycle iteration whose stamp is UTC, so its Opened is the UTC date 2026-12-03, while its archiving commit 948977b0 (2026-12-02 19:12 -0800) gives the local answer date 2026-12-02. Every window holding it refused. Q-417 and Q-418 have the same dates and would have refused too.

## Reproduction

`bats test/scripts/questions-counts.bats -f 'answered before its Opened'` against the pre-fix `scripts/questions.sh` fails with `✗ questions.sh: Q-020: answered 2026-11-12, before its Opened 2026-11-13; nothing counted` (exit 1); with the fix it passes.

## Plan (done)

1. In `cmd_counts`, append the wait only when it is >= 0; otherwise print one `⚠` line on stderr naming the ID and both dates, list the ID on a new stdout line `No wait (answered before its Opened; counted, but not in the median or max wait):` (` none` when empty), and go on. `ans[class]`, the Opened count, sittings, answer dates and the first-option read are unchanged for that entry, as acceptance criterion 1 asks ("still counts as opened and answered").
2. Usage text and the counts header comment say how such an entry is treated (criterion 4).
3. New bats case (criterion 2); the existing "refuses a malformed Needs line" case stays as is and green.

## Design choices (none with 3+ viable options)

- Where the entry is named: on stderr, as the brief specifies, and also on a stdout list line (added after review pass 1, api-consistency F1). Every other caveat kind in `counts` is a labelled stdout line ending in ` none`, and the digest step says only "paste the output" (`skills/dev-cycle/SKILL.md:1122`), so a stdout-only capture would otherwise show a Median/Max over fewer entries than Answered with no marker. Doing both keeps the brief's stderr line and the file's convention; it dominates either alone (a two-option choice, so no divergent-design run).
- Sittings and first option still count the entry: it was answered, and only its wait is unknowable. The brief's "counts as opened and answered" reads that way.
- Clamping the wait to 0 instead of skipping it: rejected, the brief says "adds no wait", and a clamp would pull the median down with an invented number.

## Constraints

H2 (fail closed and loudly): narrowed, not dropped. The refusal for a malformed line, unreadable file, duplicate ID, missing slug or unreadable answer stays; the one fault now tolerated is named on stderr and on a stdout line, and it only removes a data point. S3: no new mechanism. S8: about 30 lines.

## Gotchas

- Failure-pattern grep: FP-018, FP-063, FP-079, FP-200
  - grep: `grep -inE 'questions\.sh|ask-counter|nothing-counted|answer-date|opened|timezone|utc|local-date|over-strict|whole-run|one-bad|aborts' docs/failure-patterns.md`. The four hits match on "aborts" or "opened" (ipset add, a tmpdir mktemp, a grep pipeline in a harvest, a page-writing subcommand); none touches the ask counter or a date mismatch, so none changes the plan.
- Failure-pattern skip: the fault is in the data (an Opened written as the UTC date beside a local answer date), and the code change narrows a deliberate refusal the brief asked to narrow; no code misbehaved against its own spec, so no new FP entry.
- `bats run` merges stderr into `$output` unless `--separate-stderr`; the new case uses it to prove the name goes to stderr.

## Verification

- `scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats`: 73 of 73 ok (pass 1); re-run after each fix, see the review log below.
- Mutation: the new case fails against the pre-fix `scripts/questions.sh` (exit 1, "nothing counted").
- `scripts/confine-tests.sh --probe` exit 3, first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the run rests on `scripts/run-tests.sh` plus `scripts/hermeticity-lint --root .` (exit 0).

## Review log

- Loop pass 1 (`/code-review --loop-pass`, k=1 fact-check, security, performance, api-consistency): 0 red, 2 amber. Rubric: `docs/reviews/code-review-rubric-2026-12-09-fix-counts-skips-inconsistent-entry.md`. A1 (the Q-416 cause written backwards in the code comment, test comment and this doc) and A2 (stderr-only naming, unlike the file's stdout caveat lines) fixed; C1 and C6 fixed in this doc; C2-C5 informational, no change.
- Loop pass 2 (`92476c21..a9593b43`, k=1 fact-check and the same three critics): 0 red, 0 amber. Fixed after it: "Path A" reworded (fact-check, mostly accurate) and the stdout gloss now names the median and max wait columns (api-consistency, informational).
- Final confirming pass (full branch at 2622f079, k=3 fact-check, three critics, submitted-claims check): 0 red, 2 new amber acknowledged with revisit triggers (A3, the usage text's "opened and answered" holds per window; A4, a critic's refuted sub-second runtime claim that no branch text carries). Loop closed; rubric status passes.
