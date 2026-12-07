# Research: stale comments left by the self-improvement removal

Date: 2026-12-06
Brief: `docs/working/briefs/2026-12-06-removal-stale-comments.md`
Branch: docs/removal-stale-comments (dispatched at 0853c71f)

Failure-pattern grep: none relevant (keywords: `comment|docstring|stale|FP-023|FP-168`; FP-190 is a false comment over a fail-open bug, not doc drift)

## What the rubric rows say, checked against the tree

Source: `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md` rows A14-A19.

- **A14** (`search_dirs` called "the fallback"): confirmed. `_resolve_basename_in_dirs` in `scripts/hermeticity-lint` (lines ~582-602) runs the relative lookup and then, unconditionally, the basename search over every `search_dirs` entry, so the search is additive. Fixed in `scripts/hermeticity/adapters/README.md` (closure bullet) and `scripts/hermeticity/adapters/bash.json` (closure `_comment`). The lint's own docstring (line 569, "as the fallback") is outside Paths: listed below.
- **A15** (FP-023 for a bare `! grep`): confirmed. `docs/failure-patterns.md:310` FP-168 is "bare-bang-grep-cannot-fail-a-bats-test"; FP-023 (`:165`) is `run !` without a version floor. Fixed in `test/hermeticity-lint.bats`. The removal's research doc (:135, :139) carries the same label: listed below.
- **A16** ("two live `claude -p`"): confirmed. `test/skills/generate-reports.bash` has one `claude` invocation (line 286). README now says "a live `claude -p`".
- **A17** (spike doc says `si-morning-summary.sh` "consumes" the METRIC rows): confirmed. Rewritten in the past tense, naming the retirement merge dc54a442. Review passes corrected two drafts: `scripts/skill-usage-report.sh` still counts the events by name (pass 1), and the removed library read `via` but looked for `duration_ms`/`total_tokens` only on `skill`/`workflow` events, so it never read the completed events' fields (pass 2, from `git show 9c392ac1^:scripts/lib/si-morning-summary.sh`, the jq block near line 1245).
- **A18**, **A19**: files outside Paths (floor paths). Listed below.

`bash.json` also named the deleted `self-improvement.sh` without saying it is gone, in the singular (4d39475 fixed two suites), and said that script "held" the live `claude -p` (the call was in `scripts/lib/si-morning-summary.sh`, which it sourced); now "its two suites sourced self-improvement.sh (deleted since ...), which reached the live `claude -p` through a library it sourced".

## Design choices

None with 3+ options. One-line notes:
- README wording: "and also searches ... for every reference and on top of the first lookup", matching the newer paragraph at ~line 69 ("searched as well, by basename, for every reference"), rather than a rewrite of the bullet.
- Spike doc: keep the 2026-06-24 status note as a dated record and amend its consumer sentence, rather than adding a new note; the 2026-09-24 re-verification note already records the file's removal.

## Verification

- `bats test/hermeticity-lint.bats`: 52/52 ok.
- `scripts/hermeticity-lint --root .`: exit 0.
- `bash.json` parses as JSON (checked with `json.loads` after the edit).
- No behaviour change: only a JSON `_comment` string, Markdown, and a bats comment changed.

## For the dev cycle

Rows whose file is outside this brief's Paths (floor or out-of-scope paths), with the exact correction, for the cycle to route:

1. `scripts/hermeticity-lint:569` (A14, docstring of `_resolve_basename_in_dirs`): replace "2. BASENAME IN `search_dirs`, as the fallback for a path built from a variable" with "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable". Outside this brief's Paths, so not edited here.
2. `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135` and `:139` (A15): "FP-023" should read "FP-168" where it labels a bare `! grep` (line 135's grep list: FP-008, FP-168, FP-024; line 139: "FP-168 (a bare `! grep` in bats cannot fail the test)").
3. Same research doc `:20-21` and `:117-124` (A18): they list pass 1's three CLAUDE.md additions but not the two clauses pass 2 added (commit 36f4deee): "live ones:" and "(`scripts/lite-review.py` does not pass it yet)". The CLAUDE.md line is the source of truth; the doc should quote it or point at it.
4. `docs/decisions/log.md` row 93 (A19): "~10,600-line deletion" is the 2026-12-03 estimate; the removal's deleted files held 10,764 lines (`git show --numstat --diff-filter=D 9c392ac1`, summed), and the removal commit 9c392ac1 deleted 11,010 lines in all. Optional: the "~" marks an estimate.
5. `hooks/log-usage-post.sh:13` (found by review pass 3, not a rubric row): its comment says consumers match the completion events by (name, project, branch), but no consumer exists since the removal; `scripts/skill-usage-report.sh` only counts them by name. Outside Paths.

## Review

Three passes of `/code-review` (fact-check runs 1, 3, 3; core critics skipped each time as the diff is copy-only, signals in the rubric). Pass 3, the last the loop's cap allows, found that the spike doc's gap #5 note (line 57) still stated the consumer mechanism pass 2 corrected on line 29. It was fixed after pass 3 with the wording all three pass-3 replicates proposed, together with lines 20 and 29's "implemented" qualifier and two research-doc wording slips; those edits are doc-only and were not re-reviewed (a fourth pass needs an escalate/split decision). The rubric marks them so.
