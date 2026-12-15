Commit: 6afd43e7

# API Consistency Review: research/fix-drift-unverified-claim-score (final pass)

(Returned as a message by the api-consistency-reviewer agent of the final pass; saved by the orchestrator, condensed.)

**Scope:** `git diff 73dcbd30..6afd43e7`: the doc's required lines and owner question, the scripts' command lines, the TSV and JSON schemas, the run-dir file names, and the review files' names against `ownfile()`.

## Pass-1 fixes

| Pass-1 finding | Holds? |
|---|---|
| 1 owner entry mixes denominators | Partly: option [2] still counted rows (Finding 1) |
| 2 owner entry grammar | Yes (heading, Needs, Read glossing R43, If the answer differs) |
| 3 `severity` two meanings | Yes within each file (Finding 5) |
| 4 shape labels | Yes |
| 5 R-number collision | Yes, as acknowledged and glossed |
| 6 file list and run order | Yes; the four steps regenerate every output `cmp`-identical |
| 8 `.md.txt` named | Yes |
| 10 option [3] two axes | Yes |

All seven `docs/reviews/*` files and the research doc pass `ownfile()` (`scripts/lib/dev-cycle-read.sh:1049-1054`) for the brief stem (probe).

## Findings

| # | Finding | Severity | Location | Evidence | Confidence | Legibility-target |
|---|---|---|---|---|---|---|
| 1 | Option [2]'s "14 of 15" counts rows; the entry counts distinct claims (13 of 14) | Minor | doc :190 | `14 of 15 such claims held` against :184 `84 of 97 distinct flagged claims` | High | for-author |
| 2 | "row 77" is glossed only above the entry's heading, not inside it | Minor | doc :194 | `a decision-log row amending row 77.` | Medium | for-author |
| 3 | Review names depart from code-review's canonical names (prefix dropped; pass marker before the date) to satisfy `ownfile()`; the doc explains only the prefix; the loop-pass default cannot find the rubric, so passes need `--range`. A contract conflict between `ownfile()` and the canonical rubric name for every self-merge brief on a type-prefixed branch. | Informational | doc :149; `dev-cycle-read.sh:1049-1054`; `skills/code-review/SKILL.md:113` | `( "$b" == "$2.md" \|\| "$b" == *"-$2.md" )` | High | for-orchestrator-synthesis |
| 4 | The run list shows bare invocations of 100644 scripts | Informational | doc :202-208 | `1. \`extract-replay-rows.py ../fix-drift-replay-2026-12-15\` gives` | High | for-author |
| 5 | One value, two field names (`severity`/`finding_severity`; `loop_outcome`/`loop_says`) | Informational | run-dir headers | `replay-scored.tsv:1`, `recorded-rows.tsv:1` | High | for-author |
| 6 | The doc names R38 where `rates.txt` prints H55-r5-4 for the same claim | Informational | doc :123 | `distinct wrong claims caught by no other pass: 5 of 13: H55-r4-4, H55-r5-4, R25, R43, R60` | High | for-author |

## What Looks Good

Run-dir conventions, the `.sh.txt` driver with pinned SHAs, uniform `Usage: python3 -I` docstrings, input validation before printing, byte-identical regeneration, the sibling-shaped doc with `Failure-pattern grep:` in gate form, and the owner entry's grammar.

## Overall Assessment

Consistent with repo conventions; pass 1's fixes hold except option [2]'s denominator. Findings 1 and 2 are the owner-facing items, a few words each. Finding 3 is a repo-level contract conflict worth routing to the cycle.

## Goal-Alignment Note
- Success criterion (restated verbatim): "an API-consistency review in the skill's format, returned as your final message."
- Answered: yes
- Out of scope: the numbers' correctness beyond Finding 1; code quality, performance, security; the pass-1 files' wording.
- Escalate: Finding 3 for orchestrator synthesis (route the `ownfile()` / canonical-name conflict to the dev cycle).
- Decisions I made: treated the owner entry as the text from its heading to the "Not this branch's work" bullets; rated Finding 3 Informational because it is documented and forced by a gate.
