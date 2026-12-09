# Research: `questions.sh counts` missing-slug refusal, refusal tests, archive_dates comment

Brief: docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md (dispatched at 22354e65).
Source findings: rubric rows C11 and C12 of docs/reviews/code-review-rubric-2026-12-09-fix-counts-skips-inconsistent-entry.md.

## Findings

- `cmd_counts` (scripts/questions.sh) read `parse_entries` rows (`id route opened status slug summary`, tab-separated) with `IFS=$'\t' read`. A tab is IFS whitespace, so consecutive tabs collapse: an empty slug let the summary land in `slug`, and the `[[ -n "$slug" ]]` refusal fired only when the summary was empty too. Reproduced: the new bats case fails on main's script (the entry is counted, exit 0).
- Empty route, Opened or Status shift too, but each shift lands in a field whose regex refuses it (malformed Needs line), so only the slug case was silent.
- The unreadable-answer refusal (`cannot be read for ID's answer (...)`) fires when ANSWER_AWK prints something other than keep/drop/done/unrecognized for an answered judgment entry: `odd`, `unbalanced`, `quoted`, `dup`, `open` or nothing. An unclosed fence at the end of the archive gives `unbalanced N`; that is the test's trigger. Not a behaviour change, so its case passes on main as well.
- `archive_dates` comment glossed the author date as "the dev cycle's local `date +%F`" and said nothing of Opened. The brief (C12) says Opened is written from the cycle's UTC iteration stamp; the pass-1 fact-check found that true of only 6 of the 186 entries whose adding commit straddled UTC midnight (Q-227, Q-228, Q-416 to Q-419); the other 180 carry the local date. No script writes Opened. So the comment now says Opened is usually the same local date and the cycle has written some from its UTC stamp, which is AC3's point (the two can disagree by a day) without stating the exception as the rule. A deviation from AC3's literal wording, recorded here and in the marker.
- Other `IFS=$'\t' read` loops over `parse_entries` exist in `check`, `index`, `open` and `migrate` (out of scope: other subcommands). `check` still catches an empty slug through its heading regex (its own missing-slug line has the FP-209 shape); `index` (lines ~541, ~548) builds the anchor from the summary and `open` prints the summary in the slug column. Left for the cycle to file: fix the delimiter in the shared row contract, not per reader.

## Gotchas

- Failure-pattern grep: no matches found
  (grep: `ifs|delimiter-handling|empty-field|field-shift|questions\.sh|ask-counter|missing-slug`; hits were other delimiter bugs, FP-080, FP-101, FP-122, FP-144, FP-169, FP-199, FP-208, none about IFS-whitespace collapse, so none applies here.) This fix adds FP-209.

## Design notes (one line each; no choice had 3+ viable options that a constraint left open)

- Field separator: swap tabs for `\037` in the captured rows and read with `IFS=$'\037'` (the brief's own suggestion, two lines) over a manual parameter-expansion split (about ten lines) or changing `parse_entries`' output (shared by other subcommands, out of scope). Path A. A literal `\037` already in a file would shift fields unseen (pass-1 review: a Status `OPEN\037merge-x` counted as a merge), so any `\037` in the parsed rows stops the count, named by the entry's ID, with its own bats case (H2: unmodelled input refuses); one only in the summary is refused too though it shifts nothing, and one in a body line is not read at all. Residual, unchanged from main: a tab typed inside a field still splits it; `check` catches that in the slug, route or Opened, but a tab in Status (`OPEN<TAB>merge-x`) passes `check` and `counts` counts it as a merge (pass-2 review). Not guarded here, since a tab in a summary is legitimate; it belongs with the shared-row-contract follow-up. The substitution is cheap only under the script's `LC_ALL=C` (3 ms today; quadratic under a UTF-8 locale, per the pass-1 performance review).
- Tests: three `@test`s next to the other refusal cases; the missing-slug case covers both with and without a summary, and the separator-byte case (added after review) fails on the pass-1 script (exit 0, counted).
- AC5: the `counts` usage text in scripts/questions.sh names no refusals, and no user-facing doc describes them (skills/dev-cycle/SKILL.md only says to paste the counter's output); nothing to update.

## Verification

- `scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats`: 75 ok, 0 not ok at 444f5853; 76 ok, 0 not ok after the pass-1 fixes.
- `scripts/confine-tests.sh --probe` exit 3, first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the run above plus `scripts/hermeticity-lint --root .` (exit 0, 139 files, no unstubbed network spawns) stand in.
- New missing-slug case run against main's scripts/questions.sh: fails (exit 0, table printed).
