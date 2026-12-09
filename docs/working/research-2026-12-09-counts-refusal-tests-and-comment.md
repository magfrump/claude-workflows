# Research: `questions.sh counts` missing-slug refusal, refusal tests, archive_dates comment

Brief: docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md (dispatched at 22354e65).
Source findings: rubric rows C11 and C12 of docs/reviews/code-review-rubric-2026-12-09-fix-counts-skips-inconsistent-entry.md.

## Findings

- `cmd_counts` (scripts/questions.sh) read `parse_entries` rows (`id route opened status slug summary`, tab-separated) with `IFS=$'\t' read`. A tab is IFS whitespace, so consecutive tabs collapse: an empty slug let the summary land in `slug`, and the `[[ -n "$slug" ]]` refusal fired only when the summary was empty too. Reproduced: the new bats case fails on main's script (the entry is counted, exit 0).
- Empty route, Opened or Status shift too, but each shift lands in a field whose regex refuses it (malformed Needs line), so only the slug case was silent.
- The unreadable-answer refusal (`cannot be read for ID's answer (...)`) fires when ANSWER_AWK prints something other than keep/drop/done/unrecognized for an answered judgment entry: `odd`, `unbalanced`, `quoted`, `dup`, `open` or nothing. An unclosed fence at the end of the archive gives `unbalanced N`; that is the test's trigger. Not a behaviour change, so its case passes on main as well.
- `archive_dates` comment said the author date matched "the dev cycle's local `date +%F`" without saying Opened is not local; Opened is written from the cycle's UTC iteration stamp (C12; the in-loop Q-416 comment in `cmd_counts` already said so).
- Other `IFS=$'\t' read` loops over `parse_entries` exist in `check`, `index`, `open` and `migrate` (out of scope: other subcommands). `check` still catches an empty slug through its heading regex; `index` (line ~548) would shift a summary into an empty slug's column. Left for the cycle to file.

## Gotchas

- Failure-pattern grep: no matches found
  (grep: `ifs|delimiter-handling|empty-field|field-shift|questions\.sh|ask-counter|missing-slug`; hits were other delimiter bugs, FP-080, FP-101, FP-122, FP-144, FP-169, none about IFS-whitespace collapse, so none applies here.) This fix adds FP-209.

## Design notes (one line each; no choice had 3+ viable options that a constraint left open)

- Field separator: swap tabs for `\037` in the captured rows and read with `IFS=$'\037'` (the brief's own suggestion, two lines) over a manual parameter-expansion split (about ten lines) or changing `parse_entries`' output (shared by other subcommands, out of scope). Path A. Residual: a literal `\037` byte inside a heading or Needs field would shift fields again; every shift but a contrived Opened value lands on a field whose regex refuses it, and such a file is a hostile-author shape (constraints S1).
- Tests: two `@test`s next to the other refusal cases; the missing-slug case covers both with and without a summary.
- AC5: the `counts` usage text in scripts/questions.sh names no refusals, and no user-facing doc describes them (skills/dev-cycle/SKILL.md only says to paste the counter's output); nothing to update.

## Verification

- `scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats`: 75 ok, 0 not ok.
- `scripts/confine-tests.sh --probe` exit 3, first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the run above plus `scripts/hermeticity-lint --root .` (exit 0, 139 files, no unstubbed network spawns) stand in.
- New missing-slug case run against main's scripts/questions.sh: fails (exit 0, table printed).
