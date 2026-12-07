# Research: corrections the stale-comments loop routed out (removal follow-up)

Brief: `docs/working/briefs/2026-12-06-removal-followup-corrections.md` (at 680e0daa).
Source list: the "For the dev cycle" section of
`docs/working/research-2026-12-06-removal-stale-comments.md` (five items).

## Confirmation against main (acceptance item 1)

All five items still hold at 680e0daa; none is dropped.

1. `scripts/hermeticity-lint` `_resolve_basename_in_dirs` docstring called the
   `search_dirs` lookup "the fallback". The code runs lookup (2) for every token, after
   (1), with no `continue` between them; (1) only runs for a plain path token, so (2) is
   the only lookup that resolves a `$VAR` path. Confirmed stale.
2. The removal research doc labelled the bare `! grep` pattern FP-023 (lines 135, 139).
   `docs/failure-patterns.md`: FP-023 is
   `bw02-run-bang-assertion-ambiguous-without-version-floor`; FP-168 is
   `bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion`. Confirmed.
3. Commit 36f4deee changed `CLAUDE.md` line 10 by adding "live ones:" and
   "(`scripts/lite-review.py` does not pass it yet)"; the removal research doc (lines
   20-21, 117-124) lists only pass 1's three additions. Confirmed.
4. Decision-log row 93 says "~10,600-line deletion". Measured: `git diff --shortstat
   9c392ac1^ 9c392ac1` gives 11,010 deletions; `git show --numstat --format=
   --diff-filter=D 9c392ac1`, summed, gives 10,764 lines in 33 deleted files.
   Note: the brief's cited command, `git diff --shortstat dc54a442^1 dc54a442`, gives
   11,016 deletions, because the merge also carries the unit's four docs commits; the
   row cites the removal commit 9c392ac1, whose count (11,010) is the one the brief and
   the source list name.
5. `hooks/log-usage-post.sh` line 13 says consumers pair the completion events.
   `git grep skill_completed` outside working docs finds only the hook, its bats file and
   the spike doc; `scripts/skill-usage-report.sh` groups every event by (event, name)
   and counts. Confirmed: nothing pairs them.

## Design choices

No choice has 3+ viable options, so no divergent-design pass. One-line notes:

- Research-doc corrections: inline italic "(Later correction, 2026-12-06: ...)" notes
  beside the original text, so the record keeps what was first written. The FP number
  itself is replaced in the "Failure-pattern grep:" line and the bullet (the brief asks
  for FP-168 there), with the note saying what it read before.
- Row 93: replace the estimate with the measured counts and say inline it was corrected
  and when, citing the removal commit.
- Hook comment: say no consumer pairs the events and what reads them today, keeping the
  pairing recipe as a conditional for a future consumer. Comment lines only, so
  `hooks/live-verify-gate.sh`'s comment-only narrowing applies.
- Hermeticity-lint: the source list's exact replacement wording, kept to the docstring.

Failure-pattern grep: none (keywords: `stale comment|comment|estimate|record`; no entry is about a comment or record left stale after a removal)

## Verification

- `bats test/hermeticity-lint.bats`, `bats test/hooks/log-usage-post.bats` (the only bats
  file naming `hooks/log-usage-post.sh`), `scripts/hermeticity-lint --root .`.
