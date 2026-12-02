# Research: pr-prep's size cap says generated output does not count

Brief: `docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md` (at 11057df9)
Branch: `docs/size-cap-excludes-generated-output`
Workflow: research-plan-implement (no plan-approval gate), then pr-prep Step 0 and its review-fix loop.

## Motive

The owner's answer to Q-376 line B1 (2026-11-25, the archived entry that asked about 28 roadmap Ideas at once): "I'd lean toward reports not counting toward cap size". Step 1a's prose said "code lines", but its command left out only `docs/`, so data-only units read as far past the 800-line limit on the literal count.

## Findings

Every first-parent merge to main since 2026-11-10 counted with step 1a's old command, those past 800:

| Merge | Unit | Old count | Where the lines are | New count |
|---|---|---|---|---|
| 19650997 | measure/q377-skill-pass-vs-one-reviewer | 10865 | all `runs/review-arms/q377-2026-11-25/` | 0 |
| 4f1e4150 | measure/regenerate-skill-reports | 16087 | all `test/skills/*/output/` | 0 |
| eddcaf16 | measure/a8-settling-runs | 11630 | all `runs/review-arms/a8-2026-11-20/` | 0 |
| 358c2332 | measure/a8-token-measurement | 4092 | all `runs/review-arms/a8-2026-11-19/` | 0 |
| 58efb632 | fix/report-findings-f8-f12 | 5284 | mostly `test/skills/*/output/`, plus eval-helper, bats, expected-verdict, criteria and fixture changes | 246 |
| 7df8055c | refactor/board-split | 928 | code | 928 |

The first four are the Idea's four data-only units. The board split, the one real code unit past 800, still counts in full, so the change does not hide the case decision-log row 62's revisit trigger watches.

How a path is known to be generated: by directory.

- `test/skills/*/output/` holds only `.report.md`, `.stamp` and `.transcript.jsonl` files (179 + 179 + 14 tracked), all written by the skill-eval runners.
- `runs/` holds review-arm and cross-model run data (md, txt, json, log, jsonl, out; about 780 files). It also holds code: run scripts, shims and merge tools (sh, py; about 860 lines) and corpus and probe files (ts, mjs, js, tsx; about 730 lines), about 1,590 lines in all. They are part of the run record, not shipped harness code.

## Design choices

How generated paths are named (three viable options, so a divergent-design pass):

| Option | What | Against the constraints |
|---|---|---|
| A. Directory list in the pathspec (`runs/`, `test/skills/*/output/`) | Two exclude pathspecs plus one sentence | Simple, one source of truth in step 1a (S3); H1-safe, since a list in the doc is read, not set by the unit |
| B. Extension list (`*.report.md`, `*.stamp`, `*.jsonl`, ...) | Exclude by file type | Fragile: `.md` is this repo's product, so an extension rule either misses run data or drops real skill text |
| C. A `.gitattributes` marker (`linguist-generated`) and an `attr:` pathspec | The unit marks its own generated files | H1: attributes in a checkout the unit can write become the gate's logic, and a unit can mark itself out of the cap; also a dot path and a second mechanism |

Path A: A dominates. The residual it accepts: run harness scripts and corpus code under `runs/` (about 1,590 lines today) do not count toward the cap. They are still reviewed, as the cap governs unit size, not what review covers; and S1 keeps a hostile author out of scope.

Other choices (one line each):

- Where the other cap quotes go: pr-prep's own checklist, `guides/completion-signals.md`, `guides/pr-prep-quick-ref.md` and `skills/code-review/references/chat-synthesis.md` said "outside `docs/`"; each now points at step 1a's count instead of restating the path list (S3). `workflows/review-fix-loop.md` already links to step 1a (out of scope).
- The pin: a new `test/pr-prep-size-gate.bats` that greps the sentence and runs the doc's own count line against a scratch repo, rather than a text grep of the pathspec, so a reworded but broken pathspec also fails; it runs from a subdirectory, so an unanchored pathspec fails too. Mutation-checked: removing either exclusion, or the `top` anchoring from one, fails case 2, dropping the `glob` magic or widening `*` to `**` fails case 3, removing the sentence fails case 1.
- Glob: `':(top,exclude,glob)test/skills/*/output/**'` so `*` stays inside one directory level; case 3 checks that an `output/` elsewhere, or two levels below `test/skills/`, still counts.

## Gotchas

Failure-pattern grep: FP-068 (unrelated; see below)

The grep was `rg -n -i 'size.?cap|size gate|pathspec|generated|numstat|line count' docs/failure-patterns.md`; its one hit, FP-068 (gate artifacts deleted with a worktree), matches only the word "generated" and is unrelated, so no failure pattern concerns the size count.

## Files read

Last verified: 2026-12-01
workflows/pr-prep.md
workflows/review-fix-loop.md
docs/roadmap.md
docs/constraints.md
docs/decisions/log.md
docs/failure-patterns.md
guides/completion-signals.md
guides/pr-prep-quick-ref.md
skills/code-review/references/chat-synthesis.md
test/workflow-required-sections.bats
scripts/run-tests.sh
runs/
test/skills/

## For the dev cycle

- `skills/dev-cycle/SKILL.md` was not edited (an In flight branch changes it). It does not quote the size cap (a grep for "size cap", "400", "800 " and "step 1a" finds nothing relevant); its "outside `docs/`" lines are the release question's path list (around 286) and the review-record gate's path classes (899-902), so the skill needs no change for this rule.
- Decision-log row 62 still says the cap is "counted outside `docs/`"; the owner or the cycle may want an amendment line citing Q-376 line B1 (`docs/decisions/` is not this loop's to edit).
- The roadmap Idea's second half ("record the in-loop size re-check") is not part of this brief and stays open.
