# Research: the git exec-state section's added-lines accept rule

Superseded (2026-12-15): the added-lines rule this doc records never reached the default branch. The owner's Q-459 [3] replaced it with a filter on the answer reader; see `docs/working/research-2026-12-15-git-exec-state-answer-filter.md` and section 9 of the unit doc. Kept as the record of that dispatch and its review.

Date: 2026-12-10 · Brief: `docs/working/briefs/2026-12-09-git-exec-state-accept-rule.md` · Branch: `feat/git-exec-state-accept-rule` · Dispatched at: 0eff7593

The design record is the unit's research doc, continued as the brief asks: `docs/working/research-2026-12-07-git-exec-state-c2.md`, section 8 (the rule, the divergent design on how to tell which lines were added after filing, one-line choices, residuals, size). Its sections 1 to 7, pre-mortems and "For the dev cycle" still hold for the unit as a whole; the Residuals there point to section 8 for the accept rule (A20).

Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'denylist|allowlist|free.?text|prose|shape|answer|default.?allow|parse'` matched 33 lines; FP-033 (a substring denylist misses its subject) and FP-197 (an answers-file parser passed over lines it did not model) are this unit's class, a denylist over text with no closed grammar, which the added-lines rule replaces with an allowlist. None needs a new entry: their fix family (structural parse, rekey the guard) is what this design does.

Failure-pattern skip: no fix in this branch repairs a defect that shipped; every fix(...) commit here corrects code this unit adds before it merges.

Rider: added (brief criterion 9), two changed lines in step 9 of `skills/dev-cycle/SKILL.md`.

## Pre-mortem (enforcement and host-tool files)

This dispatch changes neither `devcontainer-config/install.sh` nor `cc-exit-scan.sh` beyond the copy from 82c52102 (commit c0072034, both trailers); the unit's two pre-mortems are in the C2 research doc. The accept rule's own bypass families:

1. **An objection in an unlisted shape**: every added line must read ok, so a shape needs no listing (tested: the twelve in-entry A19 shapes, a table row, `seen, but revert it`).
2. **An objection committed by another route** (before the status change, by the owner's own edit): the comparison is against the filing commit, not the last one (tested).
3. **A rewritten filed line**: a changed line is an added one (tested with the Needs line's route word).
4. **The filing commit misidentified**: the newest commit that holds the entry while no parent does; a read fault refuses (tested: a heading quoted in a fence at the filing commit); a re-filing with an answer already in it adds nothing and declines (tested).
5. **An objection in an answers file**: any line naming the ID (runs of hyphens and non-ASCII bytes folded), or continuing one, fenced or not (tested); a fault in that read refuses, whatever its exit status (pass 1, security F1).
6. **Out of scope (S1)**: a loop that forges the filing commit's text or the baseline file.

## Review

Rubrics: `docs/reviews/code-review-rubric-2026-12-10-feat-git-exec-state-accept-rule.md` (iterations 1 to 3) and `docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md` (iteration 4; Fact-check runs: 1, 3, 3, 3).

- Iteration 1 (`--loop-pass`, k=1 at 3797b4fa): 0 red, 9 amber (A1 to A9); fixed in e898d91d, A3 and A4 acknowledged with revisit triggers.
- Iteration 2 (final confirming, k=3 at 01a51fe6): R1 (an entry still OPEN passed through `check_answer`'s row 17) and A10 to A15; fixed in b1ac2e78, A11 acknowledged.
- Iteration 3 (final confirming, k=3 at 35f2a398): R2 (R1's Status read covered fenced and later Needs lines) and A16 to A19. Cap decision escalate; the owner granted iteration 4 (Q-454 [1]).
- Iteration 4 fixes (66fbc237): GES_ENTRY_AWK emits the header's Status as an S record and leaves that field out of the header's line; ges_baseline reads only the S record (R2); the skill closes only `Q-NNN: [1]` / `Q-NNN: keep` file lines and the entry names the file words (A16, A17); hyphenless IDs are read in answers files (A18); comments (A19). Research section 8 updated (486b3096).
- Iteration 4 (final confirming, k=3 at 486b3096): R2 confirmed fixed by all three fact-check runs, but a new red, R3: the entry "as filed" is its newest filing, so an objection written before a two-commit move between the questions files (or a wipe-and-restore of one) sits in the filed copy, is subtracted, and a later `seen` writes the baseline while `check_answer` reads `drop` (or `unrecognized` for a prose objection). Found by fact-check r1 and confirmed by security, architecture, api-consistency and tech-debt; re-run by the loop. Also A20 to A24 (a skill sentence, row-glob coupling, no differential test, doc overstatements, ges_names quadratic per line). Not clean: cap decision escalate, recorded at the end of the 12-14 rubric; no fix after this pass.
- `scripts/hermeticity-lint --root .`: pass. `test/scripts/git-exec-state.bats`: 12/12 at 66fbc237; `dev-cycle.bats` and `build-loop-orchestrator.bats`: 182 ok.
- `scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
- Size: 752 code lines against main (66fbc237 and 486b3096), under the ~800 limit.

## Question for the owner (iteration 4 not clean)

The fix the reviewers name for R3 is local (about 10 to 20 lines plus a bats case): refuse when more than one commit files the ID, or when the filed copy already holds an answer line (security's and architecture's options), and decline on a `drop` or `done` reading. It makes the rule a narrowing of `check_answer`, which is the convergence diagnosis's root. The options and the pick are in the branch's blocked marker.
