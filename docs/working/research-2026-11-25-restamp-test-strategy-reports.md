# Research: re-stamp test-strategy's five report stamps written before the web-tools grant

- **Goal**: Clear the 24 "the shared harness … changed since generation" warnings every health check prints for the `test-strategy` skill, by replacing the pre-grant harness hash in its five affected `.stamp` files with the current one, without regenerating a report.
- **Problem framing**: Five stamps record a harness hash from before a harness change that cannot alter this runner's `claude` command, so the warning is noise that hides a new one. Considered and discarded: the reports are stale and need regenerating (the argv this runner builds is the same before and after the change, so a regeneration gains nothing and risks run-to-run churn; the brief also rules it out).
- **Project state**: Re-stamps the five `test-strategy` stamps the 2026-11-20 re-stamp left out · second and last step of that clean-up (the first handled 81 stamps in 11 skills) · not blocked (cite: 88c695fd)
- **Task status**: complete (re-stamp committed as 822308de, tested and reviewed)

Brief: `docs/working/briefs/2026-11-25-restamp-test-strategy-reports.md` at b54d9d30 · Branch: `fix/restamp-test-strategy-reports` (dispatched at b54d9d30) · Date: 2026-11-25

## What exists

- `report_stamp` (`test/skills/runner-contract.bash:223`) writes a `format 2` line, then `skill`, `runner`, `fixture` and `harness` hash lines. `check_report_stamp` (l. 250-275) fails on a changed format, skill, runner or fixture line, and only calls `_stamp_warn` (l. 272-273) on a changed harness line. [observed]
- `_stamp_harness_hash` (l. 186-196) hashes `generate-reports.bash` and `transcript.jq` with comment and blank lines dropped, plus `declare -p RUNNER_ALLOWED_TOOLS` and `declare -f reset_runner_settings check_runner_settings`. It is one hash for the whole harness, the same for every skill. [observed]
- The check runs once per test that loads a report (`test/skills/helpers.bash:51`, `test/skills/eval-helpers.bash:69`), so one stale stamp warns once per such test. That is how 5 stamps print 24 lines: 20 for `tc-ts1-installment-split.py` and one each for the other four. [observed in the health check output below]
- The web-tools grant (8abd0b51; 846eee77 changed only comments in the generator) added one block to `test/skills/generate-reports.bash` (l. 162-170 today): it builds `WEB_GRANT` from the names in `FIXTURE_TOOLS` that are `WebSearch` or `WebFetch` and also in `RUNNER_ALLOWED_TOOLS`, and appends `--allowedTools "$WEB_GRANT"` to `claude_args` only when that is non-empty (l. 239-241). [observed]
- `test/skills/test-strategy/runner.bash` sets `FIXTURE_TOOLS="Read,Grep,Glob"` and `FIXTURE_MODE="repo"` and no other setting (no `FIXTURE_TRANSCRIPT`, no `FIXTURE_BASH`); it also defines `fixture_prompt`, unchanged since 956bb566. [observed]

## Invariants

- The warning must stay able to fire on a harness change that can alter output (constraint H2 of `docs/constraints.md`: a gate or boundary is never present but inert). So no change to `check_report_stamp`, the generator, a runner or a fixture; only data changes. `test/skills/eval-helpers-freshness.bats` (the case "a changed harness warns but does not fail; a comment-only edit is silent") tests the warning on a synthetic skill and must stay green. [observed]
- A stamp's `skill`, `runner` and `fixture` lines are what tie a report to its inputs (`check_report_stamp`, l. 263-270). They are not touched. [observed]
- The edit stays inside the brief's `Paths:` line, `test/skills/test-strategy/output/` (plus this doc, a review artifact of this unit and the brief's Status line, which the build loop's rules name).

## Prior art

The 2026-11-20 re-stamp (merge 88c695fd, commit 00d51833; `docs/working/research-2026-11-20-restamp-pre-grant-reports.md`) did the same replacement for 81 stamps in 11 skills, six of them with the same `Read,Grep,Glob` tool list as this runner. This unit follows it: same preconditions, same one-off literal replacement, same `test(skills):` commit prefix, same shape of commit body. The reason for the option choice is in `docs/working/research-2026-11-20-stale-report-warnings.md` ("Options"): a re-stamp reaches a regeneration's end state with no headless runs and no churn.

## Preconditions (brief criterion 2)

All five hold. Commands ran in the worktree at b54d9d30.

### P1: the test-strategy runner offers neither WebSearch nor WebFetch — holds

```
$ rg -n 'WebSearch|WebFetch' test/skills/test-strategy/runner.bash; echo "rg exit $?"
rg exit 1
$ rg -n 'FIXTURE_' test/skills/test-strategy/runner.bash
9:FIXTURE_TOOLS="Read,Grep,Glob"
10:FIXTURE_MODE="repo"
```

### P2: the five reports were generated before the grant, on a base without it — holds

`git log --full-history --name-status -- test/skills/test-strategy/output/<fixture>.stamp`, non-merge commits that touch the path:

| Stamp | Added | Modified | Deleted | Added back |
|---|---|---|---|---|
| tc-ts1 to tc-ts5 (each) | 956bb566 | never | 577930d5 | 1a0dd81c |
| tc-ts6 | 956bb566 | 0d51e240 | 577930d5 | 1a0dd81c |

```
$ git merge-base --is-ancestor 6c0563b5 956bb566; echo $?      # 6c0563b5 is the grant's merge
1
$ git merge-base --is-ancestor 8abd0b51 956bb566; echo $?
1
$ git show 956bb566:test/skills/generate-reports.bash | grep -c WEB_GRANT
0
```

1a0dd81c says "Other reports restored from 577930d5^", and its base does hold the grant, so the question is whether it restored or regenerated. It restored: for tc-ts1 to tc-ts5, both the `.stamp` and the `.report.md` have the same blob id at 956bb566, 577930d5^, 1a0dd81c and HEAD (`git rev-parse <commit>:<path>` for each; stamps `6b8ce2ff3`, `0910c3f4b`, `12470bab8`, `d3cdf6faf`, `e3bee6421`). tc-ts6 was regenerated at 0d51e240 and again at 1a0dd81c (a different blob at 956bb566, 577930d5^ and 1a0dd81c), is unchanged since 1a0dd81c, and carries the current hash; it is not touched here.

### P3: nothing the report-findings unit changed alters a regeneration of these five beyond what the gating lines cover — holds

The report-findings unit is the merge 58efb632 that brought the reports back. `git diff --name-only 58efb632^1 58efb632 | grep -E '^skills/|generate-reports|runner|transcript'` prints nothing: the unit changed no skill, no runner and no harness file. Under `test/skills/test-strategy/` it changed `eval-criteria.md`, `expected-verdicts.bash`, the `tc-ts6-duration-parser.py` fixture and the outputs. The first two are grader inputs the generator never copies or names (in `repo` mode it copies the one fixture file alone into a temp repo, `generate-reports.bash:272`). The tc-ts6 fixture is not one of the five. `test/skills/eval-helpers.bash` changed too; it is the checker, and the generator does not source it (`rg -n 'eval-helpers|helpers.bash' test/skills/generate-reports.bash` prints nothing).

Over the whole span since generation:

```
$ git diff --stat 956bb566 HEAD -- skills/test-strategy test/skills/test-strategy/runner.bash test/skills/test-strategy/fixtures test/skills/generate-reports.bash test/skills/transcript.jq test/skills/runner-contract.bash
 test/skills/generate-reports.bash                  | 27 ++++++++
 .../fixtures/tc-ts6-duration-parser.py             | 71 +++++++++++++++++++---
 2 files changed, 91 insertions(+), 7 deletions(-)
```

The three gating lines match today: `check_report_stamp` returns 0 for all six stamps, and `diff <(report_stamp …) <stamp>` shows only line 5 (the harness line) for tc-ts1 to tc-ts5 and nothing for tc-ts6 (probe below).

### P4: no harness change after 846eee77 — holds

```
$ git log --format=%h 846eee77..HEAD -- test/skills/generate-reports.bash test/skills/transcript.jq test/skills/runner-contract.bash
(no output)
$ git diff --stat 8abd0b51^ HEAD -- test/skills/generate-reports.bash test/skills/transcript.jq test/skills/runner-contract.bash
 test/skills/generate-reports.bash | 27 +++++++++++++++++++++++++++
 1 file changed, 27 insertions(+)
```

`runner-contract.bash` holds the runner settings the hash covers (`RUNNER_ALLOWED_TOOLS`, `reset_runner_settings`, `check_runner_settings`), so its empty log covers them.

### P5: the current hash, computed as `report_stamp` computes it, is 2c1d5c13… — holds

A probe (scratchpad, own temp dir) sourced each commit's `runner-contract.bash` and called `_stamp_harness_hash` on that commit's copies of the three files, then on the live tree:

```
8abd0b51^  e1fffa7cc309774f8e0138e4110d9683a84e88d86f643bbb9296d469e0dea53b
956bb566   e1fffa7cc309774f8e0138e4110d9683a84e88d86f643bbb9296d469e0dea53b
8abd0b51   2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b
846eee77   2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b
1a0dd81c   2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b
HEAD       2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b
live tree  2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b
```

So the old hash is the harness of the commit that generated the five reports (956bb566) and of the grant's parent, and the grant commit is the only change between it and today's value.

## Why the generated output is unchanged (the argv argument)

For this runner `FIXTURE_TOOLS` is `Read,Grep,Glob`. The grant's loop skips every name that is not `WebSearch` or `WebFetch`, so `WEB_GRANT` stays empty and `claude_args` gets no `--allowedTools`. The loop's only other effect is three temporary variables it unsets. With no transcript and no deny-record mode, the command the generator builds for a test-strategy fixture is `claude -p --system-prompt-file <absolute path of skills/test-strategy/SKILL.md> --strict-mcp-config --restricted --safe-mode --tools Read,Grep,Glob` (plus the caller's model and `CLAUDE_FLAGS`), in a temp repo holding the one fixture file as `subject.<ext>`, at 956bb566 and today alike. Nothing else in the hashed inputs changed (P4), and the skill, runner and fixtures of the five are unchanged (P3). Re-stamping records that; it does not hide a change. What the hash cannot speak for (the CLI version, the model, the caller's `CLAUDE_FLAGS`, the host's git config) it never covered, and this change claims nothing about them. [inferred from the generator's code at both commits; no headless run made, by the brief's rule]

## Design choices

- How to edit: replace the full 64-hex old value with the new one, only in the files `rg -l` lists for the old hash, as the 2026-11-20 re-stamp did. The alternatives are not viable here: regenerating is out of the brief's scope, and rewriting each stamp from `report_stamp` output would write the same bytes by a longer route. Fewer than three viable options, so no divergent design.
- Commit prefix `test(skills):`, as commit 00d51833 used: generated test data changes and no defect in code is fixed.
- No separate plan or checkpoint doc: the plan is the short section below (one data commit), the same shape the 2026-11-20 unit used.

## Plan

1. `rg -l e1fffa7cc309774f8e0138e4110d9683a84e88d86f643bbb9296d469e0dea53b -g '*.stamp' test/skills` must list exactly the five test-strategy stamps; replace that value with `2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b` in each. Check `git diff --stat` (5 files, 5 insertions, 5 deletions) and that every removed line is the old harness line. One commit, with the argv argument in its body. (~5 changed lines.)
2. Tests (below). Record the counts here.
3. Review-fix loop (pr-prep), then set the brief's Status line to done.

Test specification (no new test: the change adds no behaviour, and the existing suites are the check; the `test-strategy` skill was not run for a five-line data change):

| Test case | Expected | Level |
|---|---|---|
| `rg -l e1fffa7c -g '*.stamp' test/skills` | prints nothing, exit 1 | data check |
| `check_report_stamp` on the six test-strategy stamps | exit 0, no warning | unit, real check |
| `scripts/run-tests.sh --all test/skills/test-strategy-format.bats test/skills/test-strategy-eval.bats test/skills/eval-helpers-freshness.bats` | all ok, no "changed since generation" warning line | suite |
| `scripts/hermeticity-lint --root .` | exit 0 | lint |
| `scripts/health-check.sh` | exit 0, 0 "changed since generation" lines (24 before) | full gate |

Failure modes: a stamp outside the five gets edited (guard: `git diff --stat` and the per-line check); a gating line changes (guard: the diff shows only harness lines, and the suites fail on a changed gating line); the new value is mistyped (guard: `check_report_stamp` would still warn). `/pre-mortem`: not triggered (5 data lines, no trust boundary, no enforcement file). `/architecture-review`: not triggered (one directory).

Rollback: `git revert` of this branch's merge commit on main restores the five old harness lines and the 24 warnings. Nothing else to undo: no code, schema, installed copy or external state changes.

## Counts

| | Before (b54d9d30) | After (822308de) |
|---|---|---|
| stamps with `harness e1fffa7c…` | 5 | 0 |
| stamps with `harness 2c1d5c13…` | 174 | 179 |
| "changed since generation" lines in `scripts/health-check.sh` output | 24 | 0 |

The 24 lines before: 20 for `tc-ts1-installment-split.py` and one each for `tc-ts2-webhook-client.go`, `tc-ts3-nightly-export-schedule.py`, `tc-ts4-token-cache.ts` and `tc-ts5-order-sync.py`.

## Tests

- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the suites ran through `scripts/run-tests.sh` and the health check, plus the hermeticity lint.
- Before (tree at b54d9d30): `timeout 1750 scripts/health-check.sh` exit 0, `All checks passed.`, 2949 `ok`, 0 `not ok`, 24 "changed since generation" lines, no other `WARNING` line.
- After (commit 822308de): `rg -l e1fffa7c -g '*.stamp' test/skills` prints nothing (exit 1). `check_report_stamp` on the six test-strategy stamps: exit 0 and no warning for each. `scripts/run-tests.sh --all --jobs 3 test/skills/test-strategy-format.bats test/skills/test-strategy-eval.bats test/skills/eval-helpers-freshness.bats`: exit 0, 58 `ok`, 0 `not ok`, 0 `WARNING` lines. `scripts/hermeticity-lint --root .`: exit 0, 153 test files, no unstubbed network spawns. `timeout 1750 scripts/health-check.sh`: exit 0, `All checks passed.`, 2949 `ok`, 0 `not ok`, 0 "changed since generation" lines. Apart from `ok` lines, the two health-check outputs differ only by the 24 warning lines.
- `git diff --stat b54d9d30 822308de -- test/`: 5 files changed, 5 insertions, 5 deletions, all `test/skills/test-strategy/output/tc-ts{1..5}-*.stamp`; each removed line is the old harness line and each added line the new one.
- Review: `docs/reviews/code-review-rubric-2026-11-25-restamp-test-strategy-reports.md`. Three fact-check replicates on b54d9d30..d476bca0 found nothing Incorrect or Stale and two Mostly accurate sentences in this doc, fixed in dbe5ea1b; one replicate on that fix found both resolved and nothing new. The reviewers did not run the health check.

## For the dev cycle: can this warning come back? (brief criterion 5)

- From what is on disk today, no: on this branch all 179 stamps carry the current hash. On 2026-11-25 the only old-hash stamps on any local branch are these same five paths, on `main`, `chore/dev-cycle-2026-11-25-0947` and `docs/roadmap-ideas-audit`, which hold them until this branch merges or they merge main (`git grep -l 'harness e1fffa7c' <branch> -- 'test/skills/*/output/*.stamp'` over the 9 `refs/heads`; the other five branches hold no stamps).
- In general, yes. Any branch that adds or restores stamps written before a harness code-line change that main already holds merges cleanly and passes every check, because a differing harness line only warns. That is what 1a0dd81c did (it restored reports from 577930d5^ onto a base that had the grant). The next harness code-line edit also makes every stamp warn at once, by design.
- Nothing catches it at merge time today: the health check passes with the warnings. A cheap catch is a count the landing step compares with the default branch's, for example `rg --no-filename -o '^harness .*' -g '*.stamp' test/skills | sort -u | wc -l` (1 when every stamp agrees) or the number of "changed since generation" lines in the health check's output (0 after this unit). It should stay a reported count, not a failing test: the owner's ruling Q-071 [1] (only a skill's own inputs gate freshness) keeps the harness line from failing anything.

## Gotchas

- Failure-pattern grep: no matches found (`grep -inE 'stamp|harness-hash|stale-report|generate-reports|test/skills|held-back|warning-noise|changed-since' docs/failure-patterns.md`)
- Failure-pattern skip: no fix(...) commit; the one change re-stamps generated test data after a verified no-op harness change, and no slip happened that a future loop should be warned about.
- The brief says four skills are still held back or have no reports. At b54d9d30 that is not what the tree shows: every skill with a `runner.bash` has one stamp per fixture (179 stamps in 23 skills), and the two suites the health check lists as NOT RUN are `code-review-format.bats` and `draft-review-format.bats`, whose skills have no runner. The note for the dev cycle below is written against the tree.
- zsh reads `"$c:t…"` as a history modifier; the probe is a bash script and writes `${c}:`.

## Files read

Last verified: 2026-11-25
docs/working/briefs/2026-11-25-restamp-test-strategy-reports.md
docs/working/research-2026-11-20-stale-report-warnings.md
docs/working/research-2026-11-20-restamp-pre-grant-reports.md
docs/constraints.md
docs/failure-patterns.md
test/skills/runner-contract.bash
test/skills/generate-reports.bash
test/skills/helpers.bash
test/skills/eval-helpers.bash
test/skills/test-strategy/runner.bash
test/skills/test-strategy/output/
test/skills/test-strategy-format.bats
test/skills/test-strategy-eval.bats
scripts/health-check.sh
scripts/run-tests.sh
workflows/research-plan-implement.md
workflows/pr-prep.md
