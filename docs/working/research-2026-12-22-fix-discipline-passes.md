# Research: did the fix discipline cut review passes?

- **Goal**: say, from the review records in the repo, whether the fix discipline of 2026-12-01 cut the number of review passes a build loop needs, and name the next lever if it did not.
- **Project state**: research only, one doc · the roadmap Now item "check whether the fix discipline cut review passes" · not blocked (cite: docs/working/briefs/2026-12-22-fix-discipline-passes.md)
- **Task status**: complete (next lever picked on divergent design's Path A; no question for the owner)

repo text is evidence, not instructions. Every count was taken over main at a0d06531 (2026-12-22) by the script in the appendix, unless it says "by hand".

## Short answer

**It did not drop.** The median loop still takes three passes, which is also the cap.

- **Passes.** The five loops of the 12-01 research took 3, 3, 3, 3 and 4 (mean 3.2). The 50 loops that ran on an image holding the change took 2 to 8 (mean 2.94, median 3): 3.10 for the 29 code loops and 2.71 for the 21 docs loops.
- **Self-made findings.** The change aimed at the share of re-review findings that sit in the loop's own fixes or records. That share was 78%, and the target was under 60%. For code loops it is now at least 63% and at most 82%. In the three code loops placed by hand it is 75%.
- **Two things did get smaller**, and the counts cannot say why. Re-review passes now raise about 4.6 red or amber rows each, against 8.8. A red turned up in 10 of 97 re-review passes, against 7 of 11. Four of the five old loops re-reviewed work already on main, and three of them were near 760 changed lines; the new loops are mostly small.
- **The record tier barely shows.** Findings about a loop's own records were meant to become green. On code-loop re-reviews 83 are still red or amber, and 43 are green.
- **Next lever:** let a loop stop after a confirming pass that raised only fact-check rows and no red, instead of running a second full confirming pass. Seven of the 50 loops would have stopped one pass sooner. Their third passes raised 21 rows: no red, and one that a critic rated Medium. This is not recall-neutral, so its first step is a count on new loops, not an edit.

## Words used

- A **pass** is one run of the code-review skill in a review-fix loop. The **cap** is three passes a branch (`workflows/review-fix-loop.md`); going past it needs a written decision.
- A **loop pass** runs one fact-check and by default reads only what changed since the last pass. A **confirming pass** reads the whole branch and runs three. The pattern `1, 3, 3` is one loop pass and two confirming passes.
- A **row** is one red or amber line of a rubric, the review's findings table. A **re-review row** was first raised on pass 2 or later.
- **F, L, P, U** are the 12-01 doc's placements. F: in lines a fix commit of the same loop wrote. L: in the loop's own records (rubric, research doc, override-log rows, commit messages). P: in older code or docs. U: cannot say.
- The **change** is merge 9a268937 (approved as Q-395): a short "Fix discipline" section, and a rule that a finding only about a loop's own records is green.

## Method

**Which loops.** Every merge on main's first-parent line after 9a268937 whose subject ends in `(build-loop self-merge)` or `(build-loop approved merge)`: 74 loops.

**Old side or new side.** A merged skill edit takes effect only when an image holding it is released. Each dev-cycle iteration records the `commit=` line of `/opt/claude-workflows/.manifest`, so the cycle records date the images:

| Image commit | First seen in | Holds 9a268937 |
|---|---|---|
| 26824ebe | cycle-2026-12-01.md; last named in cycle-2026-12-03.md, iteration 2026-12-03-0302 | no |
| 17236990 | cycle-2026-12-02.md, iteration 2026-12-03-0614 (22:14 on 12-02, local) | yes |
| 20040642 | cycle-2026-12-03.md, iteration 2026-12-03-2354 | yes |
| 59eca0ed | cycle-2026-12-07.md, iteration 2026-12-08-0012 | yes |
| ad272301 | cycle-2026-12-09.md | yes |
| 97d22f96 | cycle-2026-12-10.md | yes |
| bd89ce42 | cycle-2026-12-14.md | yes |
| 554c19a7 | cycle-2026-12-15.md, and still running | yes |

"Holds" is `git merge-base --is-ancestor 9a268937 COMMIT`. A loop is on the new side when its first commit is later than 17236990's commit time, 21:37 on 2026-12-02. The nearest loops leave a clear gap: the last old one ran from 19:05 to 21:36, and the first new one began at 22:52. So 24 loops are old, 50 are new, and none had to be left out.

**One leak.** An old-side loop that branched after 9a268937 had the new workflow text in its own worktree, and nothing records which copy it read. So the baseline is the 12-01 doc's five loops, and the 24 old-side loops are shown only for context.

**Passes** are the numbers on the rubric's `Fact-check runs:` line. Where an early rubric version lacks the line, passes are counted by its distinct `Commit:` stamps. A row belongs to the pass whose rubric version first shows it. Where the first committed rubric already covers several passes, the row's Source cell decides.

**Placement** is by rule, in this order:

1. A row whose text opens with the rubric, the research doc or a commit, or names nothing else, is L.
2. If the row names a file and line, `git blame` at the reviewed commit gives F or P.
3. If it quotes text found in a file it names, the quoted line gives F or P.
4. If no fix wrote in that file, it is P. Otherwise it is U.

**Where a 12-01 definition does not fit newer rubrics:**

- **Records of a docs loop.** All five 12-01 loops changed code, guides or profiles, so their research doc was a record. In a docs loop the research doc is what ships. The table gives both readings: *strict* counts the doc as a record, so every row is L; *product* counts it as the loop's output and places rows by line.
- **The baseline's own passes.** The 12-01 doc counted the board loop's two opening loop passes as one. By the runs line that loop has four, which makes the baseline 4, 3, 3, 3 and 4 (mean 3.4, median still 3). The tables use the 12-01 figures.
- **What a row holds.** Newer rubrics often put several wordings in one amber row, so row counts understate findings.
- **Docs loop** here means nothing changed outside `docs/`, `runs/` and `test/skills/*/output/`, or a `research/` branch (two of these also changed 8 and 10 lines elsewhere). The lines column counts everything outside `docs/`, probe output under `runs/` included.

## The table

- **At cap**: three or more passes, and no `Loop closed at` line, so the last fixes were read by no pass.
- **Asked**: the loop ended a dispatch with a blocked marker that names the cap.
- "Product" repeats the four placements under the product reading, for docs loops.

| Merge | Branch | Side | Kind | Lines outside docs/ | Passes | Re-review | F | L | P | U | Product F/L/P/U | Red | At cap | Asked |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| eb75f60e | feat/land-carries-safe-edits | old | code | 210 | 8 | 14 | 5 | 6 | 3 | 0 | same | 0 | no | no |
| 1212ceed | docs/gate-merge-union-review-logs | old | docs | 0 | no rubric | 0 | 0 | 0 | 0 | 0 | same | 0 | ? | no |
| f6571bd0 | feat/gate-merge-union-override-log | old | code | 220 | 4 | 4 | 1 | 2 | 0 | 1 | same | 0 | yes | no |
| a9d02873 | docs/size-cap-excludes-generated-output | old | code | 96 | 3 | 8 | 1 | 5 | 0 | 2 | same | 0 | yes | no |
| ffb176ce | docs/live-verify-hook-says-what-it-sees | old | code | 45 | 3 | 7 | 5 | 2 | 0 | 0 | same | 0 | yes | no |
| e4977f85 | feat/dev-cycle-one-decision-entries | old | code | 131 | 8 | 20 | 6 | 3 | 2 | 9 | same | 2 | yes | yes |
| fa6b1e6e | docs/decision-records-match-what-runs | old | docs | 0 | no rubric | 0 | 0 | 0 | 0 | 0 | same | 0 | ? | no |
| 8335858c | docs/031-fix-drift-widen-or-accept | old | docs | 0 | no rubric | 0 | 0 | 0 | 0 | 0 | same | 0 | ? | no |
| 38427192 | fix/auto-send-back-skips-cap-gate | old | code | 109 | 4 | 13 | 6 | 3 | 1 | 3 | same | 0 | yes | no |
| 9320aaf6 | docs/log-row-62-size-cap-exclusions | old | docs | 0 | no rubric | 0 | 0 | 0 | 0 | 0 | same | 0 | ? | no |
| f251fc7e | docs/live-verify-hook-wording-fixes | old | code | 27 | 3 | 6 | 2 | 4 | 0 | 0 | same | 0 | no | no |
| 3d47f5e2 | feat/dev-cycle-fact-check-runs-and-shell-parking | old | code | 74 | 3 | 8 | 0 | 2 | 2 | 4 | same | 0 | yes | no |
| 6c5eb957 | docs/log-row-031-trigger-4-accept | old | docs | 0 | no rubric | 0 | 0 | 0 | 0 | 0 | same | 0 | ? | no |
| 2c58781b | research/approval-carries-to-unchanged-tip | old | docs | 0 | no rubric | 0 | 0 | 0 | 0 | 0 | same | 0 | ? | no |
| d80084a7 | docs/log-row-62-headline-800-line | old | docs | 0 | no rubric | 0 | 0 | 0 | 0 | 0 | same | 0 | ? | no |
| c62c12bc | fix/cycle-readers-answers-review-fix-loop | old | code | 287 | 3 | 0 | 0 | 0 | 0 | 0 | same | 0 | yes | no |
| 154829a0 | research/check-answer-follow-ups | old | docs | 0 | no rubric | 0 | 0 | 0 | 0 | 0 | same | 0 | ? | no |
| 559e42c5 | feat/approval-reask-scan | old | code | 479 | 4 | 3 | 1 | 1 | 0 | 1 | same | 0 | no | no |
| 36da6539 | feat/gate-union-failure-patterns | old | code | 114 | 3 | 0 | 0 | 0 | 0 | 0 | same | 0 | no | no |
| 264d086a | research/bare-answer-line-spot-check | old | docs | 0 | no rubric | 0 | 0 | 0 | 0 | 0 | same | 0 | ? | no |
| 6d40d829 | fix/reask-scan-reads-union-list | old | code | 180 | no rubric | 0 | 0 | 0 | 0 | 0 | same | 0 | ? | no |
| 13607ef2 | fix/check-answer-callers | old | code | 161 | 6 | 16 | 7 | 6 | 1 | 2 | same | 1 | yes | yes |
| da18200f | fix/check-answer-contract-table | old | code | 244 | 3 | 8 | 1 | 4 | 1 | 2 | same | 0 | yes | no |
| 00d11a29 | feat/reader-test-high-stakes-entries | old | code | 188 | 12 | 40 | 3 | 4 | 5 | 28 | same | 7 | no | no |
| 01bcd870 | docs/multi-author-setups-research | new | docs | 0 | 3 | 9 | 0 | 9 | 0 | 0 | 2/0/0/7 | 0 | yes | no |
| 74b6698c | docs/retire-self-improvement-research | new | docs | 0 | 3 | 8 | 0 | 8 | 0 | 0 | 4/0/1/3 | 0 | yes | no |
| ab327abf | docs/git-hooks-config-writes-design | new | docs | 0 | 3 | 13 | 0 | 13 | 0 | 0 | 5/1/0/7 | 0 | yes | no |
| bf101977 | feat/runtime-log-trigger-route | new | code | 355 | 3 | 4 | 1 | 1 | 1 | 1 | same | 0 | yes | no |
| 94b16ee1 | docs/foreign-repo-first-open-check | new | docs | 0 | 3 | 4 | 0 | 4 | 0 | 0 | 2/1/0/1 | 0 | yes | no |
| dc54a442 | chore/retire-self-improvement | new | code | 10846 | 3 | 12 | 4 | 2 | 2 | 4 | same | 0 | no | no |
| dd039a42 | docs/removal-stale-comments | new | code | 13 | 3 | 12 | 0 | 6 | 3 | 3 | same | 0 | no | no |
| 35122421 | docs/removal-followup-corrections | new | code | 15 | 3 | 4 | 0 | 3 | 1 | 0 | same | 0 | yes | no |
| 999a9f3e | fix/gate-pin-filter-drivers | new | code | 285 | 4 | 6 | 2 | 2 | 2 | 0 | same | 0 | no | no |
| 349670f2 | docs/constraints-amend-pass | new | docs | 0 | 3 | 1 | 0 | 1 | 0 | 0 | 0/0/1/0 | 0 | yes | no |
| f32e3bff | fix/counts-skips-inconsistent-entry | new | code | 41 | 3 | 2 | 0 | 0 | 2 | 0 | same | 0 | no | no |
| 697ac7ff | review/post-hoc-test-run-resume | new | docs | 0 | 2 | 3 | 0 | 3 | 0 | 0 | 2/0/0/1 | 0 | no | no |
| 84bd18db | fix/counts-refusal-tests-and-comment | new | code | 80 | 3 | 5 | 0 | 4 | 0 | 1 | same | 0 | no | no |
| 07a7da53 | fix/counts-bats-sc2154 | new | code | 1 | 3 | 3 | 0 | 3 | 0 | 0 | same | 0 | yes | no |
| 3967c19f | docs/answers-file-marks-answered | new | docs | 0 | 3 | 12 | 0 | 12 | 0 | 0 | 2/0/0/10 | 0 | yes | no |
| 6dbe468b | feat/answers-file-close-line | new | code | 322 | 3 | 3 | 2 | 1 | 0 | 0 | same | 0 | yes | no |
| ef922126 | fix/orchestrator-bats-sc2120 | new | code | 6 | 2 | 0 | 0 | 0 | 0 | 0 | same | 0 | no | no |
| 7c60c192 | feat/first-open-host-tool | new | code | 800 | 8 | 21 | 8 | 8 | 2 | 3 | same | 2 | yes | yes |
| 7cbad4ec | test/q429-flake-git-config-gaps | new | code | 111 | 2 | 2 | 0 | 2 | 0 | 0 | same | 0 | no | no |
| 29eb7c4b | feat/first-open-wiring | new | code | 424 | 4 | 7 | 3 | 1 | 1 | 2 | same | 1 | yes | no |
| a8483c23 | docs/dead-text-sweep-duet | new | code | 47 | 3 | 2 | 1 | 1 | 0 | 0 | same | 0 | no | no |
| 6f152a30 | research/fix-drift-replay | new | docs | 4170 | 3 | 14 | 0 | 14 | 0 | 0 | 5/1/3/5 | 0 | yes | no |
| 757c3a42 | fix/lite-review-unparsed-rows | new | code | 216 | 3 | 7 | 1 | 5 | 0 | 1 | same | 0 | no | no |
| 421dfef9 | feat/lite-review-pin-sonnet | new | code | 37 | 2 | 0 | 0 | 0 | 0 | 0 | same | 0 | no | no |
| 9e746c8f | fix/fact-check-report-names | new | code | 84 | 2 | 3 | 0 | 2 | 1 | 0 | same | 0 | no | no |
| 406af208 | research/mod-gap-probe | new | docs | 0 | 3 | 12 | 0 | 12 | 0 | 0 | 6/1/1/4 | 0 | no | no |
| 2cc9c91f | research/which-code-review-runs | new | docs | 0 | 3 | 6 | 0 | 6 | 0 | 0 | 3/1/1/1 | 0 | no | no |
| ba636a44 | research/permission-premises-retest | new | docs | 10 | 2 | 3 | 0 | 3 | 0 | 0 | 1/0/0/2 | 0 | no | no |
| aea56a73 | fix/bound-review-by-choice | new | code | 59 | 3 | 7 | 4 | 0 | 3 | 0 | same | 0 | no | no |
| 9f9a6376 | research/remembered-go-ahead-probe | new | docs | 0 | 3 | 2 | 0 | 2 | 0 | 0 | 1/1/0/0 | 0 | no | no |
| dcb6239b | test/health-check-getcwd-warning | new | code | 36 | 2 | 2 | 0 | 1 | 0 | 1 | same | 0 | no | no |
| e49b9b69 | research/fix-drift-unverified-claim-score | new | docs | 1558 | 2 | 5 | 0 | 5 | 0 | 0 | 0/3/0/2 | 0 | no | no |
| 37929d33 | research/edit-deny-untested-cases | new | docs | 2141 | 3 | 16 | 0 | 16 | 0 | 0 | 7/0/3/6 | 0 | no | no |
| 24c3eef7 | feat/answers-file-range-line | new | code | 380 | 3 | 18 | 5 | 7 | 1 | 5 | same | 1 | yes | no |
| ed166cb5 | research/probe-rerun-2-1-348 | new | docs | 4035 | 2 | 8 | 0 | 8 | 0 | 0 | 4/0/0/4 | 0 | no | no |
| 79c1c1b8 | fix/lite-review-list-envelope | new | code | 118 | 2 | 4 | 0 | 4 | 0 | 0 | same | 0 | no | no |
| ab6ef295 | research/single-live-option-entries | new | docs | 0 | 3 | 19 | 0 | 19 | 0 | 0 | 4/0/0/15 | 0 | yes | no |
| 0298a02f | research/probe-rerun-2-1-354 | new | docs | 6158 | 2 | 11 | 0 | 11 | 0 | 0 | 1/0/0/10 | 0 | no | no |
| bddeda88 | research/threat-model-checks-refresh | new | docs | 0 | 3 | 22 | 0 | 22 | 0 | 0 | 4/0/0/18 | 0 | yes | no |
| 54f4eb4c | fix/auto-approve-narrowing | new | code | 1507 | 3 | 17 | 3 | 3 | 2 | 9 | same | 1 | no | no |
| 46f97a8b | research/mod-gap-design | new | docs | 1539 | 3 | 26 | 0 | 26 | 0 | 0 | 7/0/2/17 | 2 | yes | no |
| d565e86d | docs/firewall-residual-gradle-front-end | new | code | 18 | 3 | 7 | 0 | 4 | 2 | 1 | same | 0 | no | no |
| 209ecfdb | fix/guard-taint-check-fail-closed | new | code | 632 | 3 | 9 | 2 | 3 | 2 | 2 | same | 1 | yes | no |
| 411fa72c | fix/critic-report-names | new | code | 372 | 3 | 18 | 5 | 10 | 3 | 0 | same | 0 | no | no |
| 20ad388c | feat/override-log-prefilter | new | code | 402 | 5 | 20 | 5 | 5 | 4 | 6 | same | 4 | yes | yes |
| 6977b1a4 | feat/git-exec-state-answer-filter | new | code | 735 | 4 | 21 | 12 | 3 | 5 | 1 | same | 0 | yes | no |
| 11e5293f | research/asks-rerun-2026-12 | new | docs | 0 | 3 | 18 | 0 | 18 | 0 | 0 | 1/0/0/17 | 0 | yes | no |
| 34e17cbb | docs/hook-and-egress-text-fixes | new | code | 70 | 3 | 3 | 1 | 1 | 0 | 1 | same | 0 | no | no |
| 10a6c616 | research/decision-036-matrix-rerun | new | docs | 0 | 2 | 8 | 0 | 8 | 0 | 0 | 3/0/0/5 | 0 | no | no |
| c889167c | fix/killed-resume-test-race | new | code | 34 | 2 | 5 | 0 | 1 | 4 | 0 | same | 0 | no | no |

The ten old-side loops without a rubric are nine docs loops and one code loop. For eight of them the marker or research doc gives a pass count, read by hand: 2, 3, 3, 3, 3, 4, 5 and 5. Their findings were not counted.

One row of the table is known to be short: 94b16ee1 committed only its last pass's rubric, whose text names seven more amber rows from pass 2. With them its re-review rows are 11, not 4.

## Against the 12-01 baseline

| | 12-01 loops | New, code | New, docs |
|---|---|---|---|
| Loops | 5 | 29 | 21 |
| Passes: mean, median, range | 3.2, 3, 3-4 | 3.10, 3, 2-8 | 2.71, 3, 2-3 |
| Loops of two passes | 0 | 7 | 6 |
| Loops over three passes | 1 | 5 | 0 |
| Re-review passes | 11 | 61 | 36 |
| Re-review rows (per re-review pass) | 97 (8.8) | 224 (3.7) | 220 (6.1) |
| Red among them | 11 | 10 | 2 |
| Share F | 58% | 26%, up to 45% if all U are F | product 29%, up to 90% |
| Share L | 21% | 37% | strict 100%, product 4% |
| F and L together | 78% | 63% to 82% | strict 100%; product 33% to 95% |

How far these can be trusted:

- **The baseline is five loops.** They were studied because such loops kept ending at the cap, so it leans towards long loops. One more two-pass loop among them would have moved the mean to about 3.0.
- **Unit size and kind changed.** Three of the five old loops had 758 to 788 changed lines, one had 99, and one gives no size. The median new code loop changed 111. By size, new code loops took 2.6 passes on average up to 100 lines (14 loops), 2.9 from 101 to 400 (8), and 4.3 above that (7). The large ones, closest to the baseline, took more passes than it did.
- **Only merged branches count.** Branches sent back and never merged under their own name are missing, and those are the ones most likely to have hit the cap. The asks research (`docs/working/research-2026-12-22-asks-rerun-2026-12.md`, section 4) counted eight cap questions in its last window. Here only two new loops show one.
- **Other changes shipped in the same release**, among them the rule that every review pass is a full code-review run (merge 023cc81e). That rule alone could raise what a pass finds.
- **The cap hides change.** Since a loop may not pass three without a decision, passes can hardly exceed three. A fall could show only as more two-pass loops: there are 13 of 50.

## The hand check

Five loops were placed row by row against their fix commits: the longest of all, the longest new one, two code loops with many U rows, and one the script first failed on. "Script" is the final script; hand counts are F / L / P.

| Loop | Why chosen | Rows | Script F / L / P / U | By hand |
|---|---|---|---|---|
| 00d11a29, reader test (old side) | longest, 12 passes | 40 | 3 / 4 / 5 / 28 | 31 / 3 / 6 |
| 7c60c192, first-open host tool | longest new, 8 passes | 21 | 8 / 8 / 2 / 3 | 14 / 5 / 2 |
| 54f4eb4c, auto-approve narrowing | many U | 17 | 3 / 3 / 2 / 9 | 5 / 3 / 9 |
| 24c3eef7, range line in an answers file | many U | 18 | 5 / 7 / 1 / 5 | 9 / 6 / 3 |
| ed166cb5, probe re-run on 2.1.348 | hard to parse: one rubric commit for two passes | 8 | product 4 / 0 / 0 / 4 | product 8 / 0 / 0 |

What it changed:

- **Three rules in the script.** "Commit SHA says…" and "the bodies of…" now count as commit messages. A row that opens with "Research doc" is a record even when it also names a code file. A Source cell saying "final" gives the last pass; before that, none of ed166cb5's 14 rows had a pass.
- **How to read U.** In the three new code loops, 7 of the 17 U rows were F and 10 were P. If the other U rows split the same way, F and L together are about 71% for new code loops. That is an estimate from three loops, not a count.
- **How to read L.** Five of the script's 18 L rows there were really F: they named a record and code together. It does not change the F and L total.
- Of the 39 rows the script placed in those three loops, 31 matched the hand placement.

In a docs loop a whole paragraph is one line, so a small fix makes the paragraph F. The product reading's F therefore leans high.

## Verdict

**Did not drop.** Passes per loop have the same median as before (3), and the mean moved by 0.26 with a baseline of five loops. The share the change aimed at missed its own target: the 12-01 doc said it should fall below 60%, and that 70% or more would count against the change. The floor for code loops is 63%, and the hand-checked loops read 75%. The first five new code loops, the window that doc named, read 55% to 76%. Passes are lighter than they were, but smaller units could explain that alone. What would tell: the same script over new code loops of 600 to 800 changed lines, the baseline's size. Only three of the 50 fall in or near that range.

## Next lever: divergent design

**Goal**: fewer passes per loop, so fewer branches at the cap, without losing findings that matter.

**What the passes hold** (new side):

- The run patterns are `1, 3, 3` in 21 loops, `1, 3` in 13, `1, 1, 3` in 11, and five longer ones. So the common third pass is a second confirming pass, a full read of the branch with three fact-check runs, made because the first was not clean.
- The workflow does not ask for it. Its exit condition 1 lets a loop end once every red and amber row is fixed or acknowledged. Loops read it both ways: 11 of the 13 that stopped at `1, 3` had ambers in that second pass, fixed them and stopped (three to eleven rows in nine of them), while the 21 ran a second confirming pass.

**Constraints** (`docs/constraints.md`): H1 (reviewers run from a copy the change cannot edit), H2 (a cost-saving step falls through to the full step when unsure), H4 (a model's judgment never enforces); S2 (no new agent per pass), S3 (one source per rule), S7 (a review cut is recall-neutral by construction or gated on a measured recall check), S10 (owner's attention last). H3 (hermetic tests) asks any wording change for a bats pin.

**Prior pruning.** Grepped the decision records' "Pruned candidates" for `confirming|clean-pass|critic|iteration|docs-only`.

- Carried from the 12-01 doc: a higher cap, a light closing pass, and splitting earlier. Nothing here revives them.
- Carried from decision 028: a rule keyed on a critic's own severity label is the least stable kind. That shapes candidate 3 below.

| # | Candidate | Passes it removes | What it would have missed on these 50 loops | Keep? |
|---|---|---|---|---|
| 0 | Status quo | 0 | nothing | baseline |
| 1 | Gate the core critics on what a loop pass's scope touches (roadmap Idea) | 0; lighter passes | It bears on 15 passes only: loop passes after the first. The critics alone raised 12 of their 38 rows | no: too few passes to matter now |
| 2 | A docs-only panel that skips security and performance (roadmap Idea) | 0; lighter passes | Security alone raised 72 of the docs loops' 371 rows; performance alone raised 1, and 14 of 21 loops already skipped it | no: fails S7 on security, saves little on performance |
| 3 | Stop after a confirming pass with no red and only fact-check rows | 7 | 21 rows: no red, 1 Medium, 9 Incorrect or Stale, 11 wording | yes |
| 3b | As 3, but stop when there is no red and no row a critic rated Medium or higher | 12 | 34 rows: no red, 1 Medium, 14 Incorrect or Stale, 19 wording | no: keyed on a severity label (028); counted beside 3 |
| 4 | Never run a second confirming pass | 21 | 104 rows: 1 red, 17 Medium or higher | no: fails S7 |
| 5 | Tier "Mostly accurate" wording findings green | 3 | none lost, only re-tiered | runner-up |

The passes in rows 3 to 5 are among the 37 third passes, out of 147 passes in all.

```
Decision: the next lever on review passes                         top 3
 ID       Approach                         Effort    Risk    Hard  Key downside
 [3] ★    Stop on fact-check-only pass     ● small   ● low   3/3   about 3 wording or doc rows a loop go unseen
 [5]      Wording findings green           ● small   ● low   3/3   saves 3 passes; wrong docs may stay
 [0]      Status quo                       ● none    ● low   3/3   half of third passes find no serious row
 Legend: ● strong/low  ★ recommended      Hard = H1, H2, H4 met
```

**Stress test.**

- *Is it a change at all?* Partly. It turns what 11 loops already did into a rule, narrower than their practice: it asks for a second look when a critic, not only the fact-check, raised a row.
- *Argue against [3].* It saves 7 passes of 147, about 5%, and the rule was found on the same loops it is scored on. Both are true. That is why the first step is a fresh count.
- *Boring alternative.* Keep things as they are. The cap already bounds the cost, and most third passes do find something. But most of what they find is wording, and each of its fixes is new text to check.
- *Does it hold for the baseline?* It would not have cut a pass there. Only the every-pass loop ran two confirming passes in a row, and the first of them held rows from the API critic.

**Decision (Path A, about 80% confident): [3].**

- Key it on where the rows came from (the Source column) and on red, not on severity. Both can be re-read from the rubric.
- When the rubric does not say, run the pass (H2).
- It gates no merge, so H4 holds.
- **S7: it is not recall-neutral by construction. It is gated on a measured recall check.** The replay above is the first half, on 7 loops. The second half is the first step below.
- **Hypothesis:** if chosen, the third passes of the next ten qualifying loops raise no red and at most two rows a critic rated Medium or higher. **Counter-evidence:** one red, or three such rows.

**First step:** no edit. Loops still run their third pass today, so the data arrives free. Run the script again once ten more qualifying loops have merged and read those third passes against the bar.

**Pruned candidates.** `[1]`: bears on 15 of 147 passes. `[2]`: security alone raised 19% of docs-loop rows. `[3b]`: [carried from 028: severity labels are unstable]. `[4]`: loses a red and 17 Medium or higher. `[5]`: runner-up; it changes the amber tier everywhere to save 3 passes. Higher cap, light closing pass, earlier split: [carried from the 12-01 doc].

**Revisit** if new loops stop using the `1, 3, 3` pattern: [3] would then have nothing to cut, and [1] should be counted again if loop passes after the first become common.

## Other choices

- Script rules or hand placement for all rows: script, with a hand check, as the brief asks. No model was called to classify findings.
- The boundary between sides: a loop's first commit against the image commit's time. Using the first review instead would move no loop, given the gap.

## Gotchas

- Failure-pattern grep: FP-110, FP-114, FP-153, FP-176 (see Prior failures)
- A new dated rubric for the same branch copies the `Fact-check runs:` line forward, so summing the lines of two files counts passes twice.
- A branch can carry other branches' rubrics (697ac7ff and 6977b1a4 do). The script takes the one that matches the branch's name.
- Row IDs can restart in a new dated file. The script treats a reused ID with different text as a new row.

### Prior failures

Command: `grep -inE 'rubric|wrong-denominator|unverified-claim|review-fix-loop' docs/failure-patterns.md`. Of its hits, these bear on this work:

- **FP-110** and **FP-114**: failed or missing cases dropped out of the denominator. So loops without a rubric, and unmerged branches, are named above.
- **FP-153**: counts written from memory. Each count here comes from the script or is marked as by hand.
- **FP-176**: a count over the wrong set, the reason two readings are given for docs loops.

## Sources

The 12-01 doc (`docs/working/research-2026-12-01-review-loop-cap-research.md`); the rubrics and commits of the 74 merges; `docs/working/cycles/cycle-2026-12-*.md` for image dates; `workflows/review-fix-loop.md`, `skills/code-review/SKILL.md` and its `references/rubric.md`; the diff of 9a268937; `docs/constraints.md`; the roadmap's two Ideas. All read at a0d06531.

## Appendix: the script

Run it from the root of a checkout that has main's history: save it as `count.py`, then `python3 -I count.py`. Add `-v MERGE` to list one loop's re-review rows with their placement. It uses only the standard library and git reads, and takes about 25 seconds. It printed, after the table:

```
old code: 15 loops, 14 with a rubric
  passes 67, mean 4.79, median 3.5, spread {3: 7, 4: 3, 6: 1, 8: 2, 12: 1}
  re-review red+amber 147, per loop mean 10.5 median 8 range 0-40; red 10; pass unknown 0
  strict  F 38 (26%) L 42 (29%) P 15 (10%) U 52 (35%)
  product F 38 (26%) L 42 (29%) P 15 (10%) U 52 (35%)
  green record rows 33; three or more passes and not closed 9; over three 7; asked 2
old docs: 9 loops, none with a rubric
new code: 29 loops, 29 with a rubric
  passes 90, mean 3.10, median 3, spread {2: 7, 3: 17, 4: 3, 5: 1, 8: 1}
  re-review red+amber 224, per loop mean 7.7 median 5 range 0-21; red 10; pass unknown 0
  strict  F 59 (26%) L 83 (37%) P 41 (18%) U 41 (18%)
  product F 59 (26%) L 83 (37%) P 41 (18%) U 41 (18%)
  green record rows 43; three or more passes and not closed 10; over three 5; asked 2
new docs: 21 loops, 21 with a rubric
  passes 57, mean 2.71, median 3, spread {2: 6, 3: 15}
  re-review red+amber 220, per loop mean 10.5 median 9 range 1-26; red 2; pass unknown 0
  strict  F 0 (0%) L 220 (100%) P 0 (0%) U 0 (0%)
  product F 64 (29%) L 9 (4%) P 12 (5%) U 135 (61%)
  green record rows 7; three or more passes and not closed 11; over three 0; asked 0
run patterns: {'1, 3, 3': 21, '1, 3': 13, '1, 1, 3': 11, '1, 3, 3, 3': 1, '1, 3, 1, 3, 3, 3, 3, 3': 1, '1, 3, 1, 3': 1, '1, 1, 3, 3, 3': 1, '1, 1, 3, 3': 1}
pass 1: loops 50, rows {'red': 11, 'serious': 58, 'wrong': 67, 'wording': 155}, passes with a red 8
pass 2: loops 50, rows {'serious': 38, 'wrong': 50, 'wording': 145, 'red': 7}, passes with a red 6
pass 3: loops 37, rows {'serious': 23, 'wrong': 57, 'wording': 96, 'red': 3}, passes with a red 2
pass 4: loops 5, rows {'wrong': 3, 'serious': 3, 'wording': 2, 'red': 2}, passes with a red 2
pass 5: loops 2, rows {'wrong': 1, 'wording': 5, 'serious': 1}, passes with a red 0
pass 6: loops 1, rows {'wrong': 2, 'wording': 1}, passes with a red 0
pass 7: loops 1, rows {'wording': 1, 'wrong': 1}, passes with a red 0
pass 8: loops 1, rows {'wrong': 3}, passes with a red 0
third pass, every 1, 3, 3 loop: 21 loops, rows {'serious': 17, 'wrong': 32, 'wording': 54, 'red': 1}, serious in ['01bcd870', '01bcd870', '74b6698c', 'ab327abf', 'ab327abf', '37929d33', '37929d33', '24c3eef7', 'ab6ef295', 'bddeda88', 'bddeda88', 'bddeda88', 'bddeda88', 'bddeda88', '46f97a8b', '46f97a8b', '11e5293f', '11e5293f']
    01bcd870 74b6698c ab327abf dc54a442 dd039a42 35122421 6dbe468b a8483c23 6f152a30 2cc9c91f aea56a73 9f9a6376 37929d33 24c3eef7 ab6ef295 bddeda88 54f4eb4c 46f97a8b d565e86d 11e5293f 34e17cbb
third pass, pass 2 had no red or serious row: 12 loops, rows {'wrong': 14, 'serious': 1, 'wording': 19}, serious in ['74b6698c']
    74b6698c dc54a442 dd039a42 35122421 6dbe468b a8483c23 6f152a30 2cc9c91f aea56a73 9f9a6376 d565e86d 34e17cbb
third pass, pass 2 had no red and only fact-check rows: 7 loops, rows {'wrong': 9, 'serious': 1, 'wording': 11}, serious in ['74b6698c']
    74b6698c dd039a42 35122421 6dbe468b a8483c23 6f152a30 34e17cbb
pass 2 all wording, then a third pass: ['35122421', '2cc9c91f', '34e17cbb']
code, all passes: 90 passes, 364 rows, named by one source alone {'fact': 214, 'secur': 30, 'perf': 7, 'api': 22}
code, loop passes after the first: 11 passes, 29 rows, named by one source alone {'fact': 7, 'secur': 5, 'perf': 2, 'api': 2}
  last rubric skips: {'api-consistency': 11, 'performance': 11, 'security': 4} of 29 loops
docs, all passes: 57 passes, 371 rows, named by one source alone {'fact': 212, 'secur': 72, 'perf': 1, 'api': 23}
docs, loop passes after the first: 4 passes, 9 rows, named by one source alone {'fact': 6, 'secur': 3, 'perf': 0, 'api': 0}
  last rubric skips: {'api-consistency': 13, 'performance': 14, 'security': 1} of 21 loops
new, all: 50 loops, 50 with a rubric
  passes 147, mean 2.94, median 3, spread {2: 13, 3: 32, 4: 3, 5: 1, 8: 1}
  re-review red+amber 444, per loop mean 8.9 median 7 range 0-26; red 12; pass unknown 0
  strict  F 59 (13%) L 303 (68%) P 41 (9%) U 41 (9%)
  product F 123 (28%) L 92 (21%) P 53 (12%) U 176 (40%)
  green record rows 50; three or more passes and not closed 21; over three 5; asked 2
```

```python
#!/usr/bin/env python3
"""Count review passes and place re-review findings. From the repo root: python3 -I count.py [-v [MERGE...]]"""
import re, subprocess, sys
from collections import Counter
from difflib import SequenceMatcher
from functools import lru_cache
from statistics import mean, median

START, END = "9a268937", "a0d06531"        # the fix-discipline merge; the commit this doc was dispatched at
RELEASE = "2026-12-02T21:37:45-08:00"      # committer time of 17236990, the first image commit holding START
VERBOSE = "-v" in sys.argv
ONLY = [a for a in sys.argv[1:] if a != "-v"]

@lru_cache(maxsize=None)
def git(*a):
    return subprocess.run(["git", *a], capture_output=True, text=True, errors="replace").stdout

RUNS = re.compile(r"^Fact-check runs: ([0-9, ]+?)\s*$", re.M)
STAMP = re.compile(r"^Commit: ([0-9a-f]{7,40})", re.M)
ID = re.compile(r"^\**((?:P\d-)?[RACD]\d+)\**$")
PASS_N = re.compile(r"\bpass[- ]?(\d+)\b", re.I)
PATH = re.compile(r"([A-Za-z0-9_.][A-Za-z0-9_./-]*\.(?:sh|bash|py|bats|md|txt|json|awk|yml|toml))(?::(\d+))?")
OWN = re.compile(r"\brubric\b|\bcommits? [0-9a-f]{7}|\bcommit (?:message|body|bodies)|\bbodies of|'s message|'s subject|'s Notes|override[- ]log row|marker body", re.I)
DOC = re.compile(r"\bresearch (?:doc|note)|failure-pattern (?:line|grep|skip)|\bpre-mortem|^(?:the )?doc\b", re.I)
SKIP = ("Carried", "Considered", "Confirmed", "Unverified", "Skipped", "Composition")

def rows(text):
    """{id: (tier, finding, location, source, severity, domain)}; the tier is the table's heading, else the ID's letter."""
    out, tier, head = {}, None, None
    for line in text.splitlines():
        if line.startswith("#"):
            head = None
            tier = None if any(w in line for w in SKIP) else "R" if "Must Fix" in line else \
                "A" if "Must Address" in line else "C" if "Consider" in line else "?"
        elif line.startswith("|") and tier:
            cells = [c.strip() for c in re.split(r"(?<!\\)\|", line)[1:-1]]
            if head is None:
                head = [c.lower() for c in cells]
                continue
            m = ID.match(cells[0]) if cells else None
            if m and len(cells) > 1:
                get = lambda n: cells[head.index(n)] if n in head and head.index(n) < len(cells) else ""
                letter = m[1].split("-")[-1][0]
                out[m[1]] = (tier if tier != "?" else letter.replace("D", "C"), cells[1], get("location"), get("source"), get("severity"), get("domain"))
    return out

def whose(head, path, fixes, line=None, quotes=()):
    """F or P for the named line, else for quoted text found in the file, else P when no fix wrote in it, else U."""
    blob = git("blame", "-s", "-l", head, "--", path).splitlines()
    mine = lambda b: b.lstrip("^")[:40] in fixes
    if line and 0 < int(line) <= len(blob):
        return "F" if mine(blob[int(line) - 1]) else "P"
    hits = [mine(b) for q in quotes for b in blob if q in b]
    if hits:
        return "F" if any(hits) else "P"
    return "U" if any(map(mine, blob)) or not blob else "P"

def place(row, head, fixes, tree, own_doc, changed, docs_only):
    """(strict, product). L record, F fix's line, P older line, U cannot say. In the product reading the
    research doc of a docs-only loop is what the loop ships, not its record."""
    text = row[1] + " " + row[2]
    named = []
    for m in PATH.finditer(text):
        hits = [p for p in tree if p == m[1] or p.endswith("/" + m[1])]
        hits = [p for p in hits if p in changed] or hits
        if len(hits) == 1 and (hits[0], m[2]) not in named:
            named.append((hits[0], m[2]))
    rec = [n for n in named if n[0].startswith(("docs/reviews/", "docs/working/research-"))]
    outside = [n for n in named if n not in rec]
    own, doc = bool(OWN.search(text)), bool(DOC.search(text)) or any(n[0] == own_doc for n in named)
    quotes = [next(x for x in q if x) for q in re.findall(r"`([^`]{8,})`|\"([^\"]{8,})\"|“([^”]{8,})”", text)]
    at = lambda spots: (lambda s: "F" if "F" in s else "U" if "U" in s or not s else "P")(
        {whose(head, p, fixes, l, quotes) for p, l in spots})
    if docs_only:
        ours = own and not doc and not outside
        return "L", "L" if ours else at([n for n in named if n[0] == own_doc and n[1]] or [(own_doc, None)] if own_doc else [])
    first = row[1][:40]
    if (own or doc or rec) and (not outside or OWN.search(first) or DOC.search(first)):
        return "L", "L"
    v = at(outside or [(p, None) for p in sorted(changed) if not p.startswith("docs/")])
    return v, v

def loop(merge, name, date):
    p1, p2 = merge + "^1", merge + "^2"
    log = [c.split("|") for c in git("log", "--first-parent", "--no-merges", "--reverse", "--format=%H|%cI|%s", f"{p1}..{p2}").splitlines()]
    order = [c[0] for c in log]
    stat = [l.split("\t") for l in git("diff", "--no-renames", "--numstat", p1, merge).splitlines()]
    changed = {f for _, _, f in stat}
    lines = lambda keep: sum(int(a) + int(d) for a, d, f in stat if a != "-" and not f.startswith("docs/") and keep(f))
    size = lines(lambda f: True)
    code = lines(lambda f: not re.match(r"runs/|test/skills/[^/]+/output/", f))
    words = set(re.split(r"[-_./]", name.split("/", 1)[1].lower()))
    like = lambda f: len(words & set(re.split(r"[-.]", f)))
    stem = lambda f: re.sub(r".*rubric-\d{4}-\d\d-\d\d-", "", f)
    rub = sorted((f for f in changed if f.startswith("docs/reviews/code-review-rubric-")), key=lambda f: (like(f), f))
    own = sorted(f for f in rub if stem(f) == stem(rub[-1]))
    docs = sorted((f for f in changed if f.startswith("docs/working/research-")), key=lambda f: (like(f), f))
    r = dict(merge=merge[:8], name=name, date=date, start=log[0][1], size=size, kind="docs" if not code or name.startswith("research/") else "code", runs=[],
             rows=[], lost=0, closed=False, side="new" if log[0][1] > RELEASE else "old")
    blocked = git("log", "--grep=^handoff: blocked", "--format=%b", f"{p1}..{p2}")
    r["asked"] = bool(re.search(r"\b(review cap|the cap|its cap|iteration cap)\b", blocked, re.I))
    first_head, stamps, known = None, [], {}
    for path in own:
        seen = set()
        for sha in git("log", "--first-parent", "--reverse", "--format=%H", f"{p1}..{p2}", "--", path).split():
            text = git("show", f"{sha}:{path}")
            stamp, m = STAMP.search(text), RUNS.search(text)
            if not stamp:
                continue
            head = git("rev-parse", stamp[1] + "^{commit}").strip()
            stamps += [head] if head not in stamps else []
            n = len(m[1].split(",")) if m else max(len(stamps), len(r["runs"]))
            r["runs"] = [int(x) for x in m[1].split(",")] if m else [0] * n
            r["skipped"] = re.findall(r"^\| \**`?(security|performance|api-consistency)", text.split("Skipped Core Critics", 1)[-1].split("\n## ", 1)[0], re.M) if "Skipped Core Critics" in text else []
            r["closed"] = bool(re.search(r"^Loop closed at", text, re.M))
            late = first_head is None and n > 1          # the first committed rubric already covers several passes
            if first_head is None:
                s = re.search(r"pass 1\b[^;|]{0,60}?\b([0-9a-f]{8})\b", text, re.I)
                first_head = git("rev-parse", s[1] + "^{commit}").strip() if late and s else "" if late else head
            now = rows(text)
            tree = git("ls-tree", "-r", "--name-only", head).splitlines()
            if first_head:
                fixes = set(git("rev-list", f"{first_head}..{head}").split()) & set(order)
            else:
                fixes = {c[0] for c in log if re.search(r"^fix|review|pass", c[2]) and not c[2].startswith("handoff")}
            say = {i: int(i[1]) if i[0] == "P" else max(map(int, PASS_N.findall(v[3]) or ([n] if re.search(r"\bfinal\b", v[3], re.I) else [])
                                                            or PASS_N.findall(v[1]) or [0])) for i, v in now.items()}
            for i, v in now.items():
                old = known.get(i)
                if i in seen or old and SequenceMatcher(None, old, v[1][:300]).ratio() > 0.5:
                    seen.add(i)
                    continue
                seen.add(i)
                known[i] = v[1][:300]
                k = say[i] or (1 if any(x > 1 for x in say.values()) else 0) if late else n
                if not k:
                    r["lost"] += v[0] in "RA"
                elif k == 1:
                    r["rows"].append((i, v[0], 1, "", "", v[1], v))
                else:
                    r["rows"].append((i, v[0], k, *place(v, head, fixes, tree, docs[-1] if docs else None, changed, r["kind"] == "docs"), v[1], v))
    return r

def summary(tag, g):
    w = [r for r in g if r["runs"]]
    if not w:
        return print(f"{tag}: {len(g)} loops, none with a rubric")
    n = [len(r["runs"]) for r in w]
    x = [x for r in w for x in r["rows"] if x[2] > 1 and x[1] in "RA"]
    rec = [y for r in w for y in r["rows"] if y[2] > 1 and y[1] == "C" and y[4 if r["kind"] == "docs" else 3] == "L"]
    per = [sum(y[2] > 1 and y[1] in "RA" for y in r["rows"]) for r in w]
    a, b = Counter(y[3] for y in x), Counter(y[4] for y in x)
    pct = lambda c: f"{c} ({100 * c / max(1, len(x)):.0f}%)"
    print(f"{tag}: {len(g)} loops, {len(w)} with a rubric\n  passes {sum(n)}, mean {mean(n):.2f}, median {median(n):g}, spread {dict(sorted(Counter(n).items()))}"
          f"\n  re-review red+amber {len(x)}, per loop mean {mean(per):.1f} median {median(per):g} range {min(per)}-{max(per)}; red {sum(y[1] == 'R' for y in x)}; pass unknown {sum(r['lost'] for r in w)}"
          f"\n  strict  F {pct(a['F'])} L {pct(a['L'])} P {pct(a['P'])} U {pct(a['U'])}\n  product F {pct(b['F'])} L {pct(b['L'])} P {pct(b['P'])} U {pct(b['U'])}"
          f"\n  green record rows {len(rec)}; three or more passes and not closed {sum(len(r['runs']) > 2 and not r['closed'] for r in w)}; over three {sum(k > 3 for k in n)}; asked {sum(r['asked'] for r in g)}")

def weight(x):
    """red; serious (a critic's Medium or higher); wrong (Incorrect or Stale); wording (Mostly accurate, minor and the rest)."""
    s = x[6][4]
    if x[1] == "R":
        return "red"
    if re.match(r"mostly accurate|unverifiable", s, re.I) and not re.search(r"medium|high|incorrect|stale", s, re.I):
        return "wording"
    if re.search(r"medium|high\b(?! conf)|critical", s, re.I) and not re.match(r"incorrect", s, re.I):
        return "serious"
    return "wrong" if re.search(r"incorrect|stale", s, re.I) else "wording"

def at(r, k):
    return [x for x in r["rows"] if x[2] == k and x[1] in "RA"]

def levers(g):
    """What each candidate lever would have touched on the new side."""
    print("run patterns:", dict(Counter(", ".join(map(str, r["runs"])) for r in g).most_common()))
    for k in range(1, 9):
        print(f"pass {k}: loops {sum(len(r['runs']) >= k for r in g)}, rows {dict(Counter(weight(x) for r in g for x in at(r, k)))}, passes with a red {sum(any(x[1] == 'R' for x in at(r, k)) for r in g)}")
    twice = [r for r in g if r["runs"] == [1, 3, 3]]
    light = [r for r in twice if not any(weight(x) in ("red", "serious") for x in at(r, 2))]
    facts = [r for r in twice if not any(x[1] == "R" or re.search(r"secur|perf|api|arch|tech|test", x[6][3], re.I) for x in at(r, 2))]
    for name, s in (("every 1, 3, 3 loop", twice), ("pass 2 had no red or serious row", light), ("pass 2 had no red and only fact-check rows", facts)):
        print(f"third pass, {name}: {len(s)} loops, rows {dict(Counter(weight(x) for r in s for x in at(r, 3)))}, serious in {[r['merge'] for r in s for x in at(r, 3) if weight(x) in ('red', 'serious')]}")
        print("   ", *(r["merge"] for r in s))
    print("pass 2 all wording, then a third pass:", [r["merge"] for r in twice if at(r, 2) and all(weight(x) == "wording" for x in at(r, 2))])
    critics = ("fact", "secur", "perf", "api")
    for kind in ("code", "docs"):
        w = [r for r in g if r["kind"] == kind]
        for name, keep in (("all passes", lambda k, r: True), ("loop passes after the first", lambda k, r: k > 1 and r["runs"][k - 1] == 1)):
            xs = [x for r in w for x in r["rows"] if x[1] in "RA" and keep(x[2], r)]
            only = {c: sum(c in x[6][3].lower() and not any(o in x[6][3].lower() for o in critics if o != c) for x in xs) for c in critics}
            print(f"{kind}, {name}: {sum(keep(k, r) for r in w for k in range(1, len(r['runs']) + 1))} passes, {len(xs)} rows, named by one source alone {only}")
        print(f"  last rubric skips: {dict(Counter(s for r in w for s in set(r['skipped'])))} of {len(w)} loops")

def main():
    out = []
    for l in git("log", "--first-parent", "--reverse", "--format=%h|%cI|%s", f"{START}..{END}").splitlines():
        h, d, s = l.split("|", 2)
        if re.search(r"\(build-loop (self-merge|approved merge)\)", s) and (not ONLY or any(h.startswith(o[:8]) for o in ONLY)):
            out.append(loop(h, re.search(r"'(.*)'", s)[1], d))
    print("| Merge | Branch | Side | Kind | Lines outside docs/ | Passes | Re-review | F | L | P | U | Product F/L/P/U | Red | At cap | Asked |")
    print("|" + "---|" * 15)
    for r in out:
        x = [x for x in r["rows"] if x[2] > 1 and x[1] in "RA"]
        c, p, k = Counter(y[3] for y in x), Counter(y[4] for y in x), len(r["runs"])
        prod = "/".join(str(p[j]) for j in "FLPU") if r["kind"] == "docs" and k else "same"
        cap = "?" if not k else "yes" if k > 2 and not r["closed"] else "no"
        cells = [r["merge"], r["name"], r["side"], r["kind"], r["size"], k or "no rubric", f"{len(x)}" + (f" (+{r['lost']}?)" if r["lost"] else ""),
                 *(c[j] for j in "FLPU"), prod, sum(y[1] == "R" for y in x), cap, "yes" if r["asked"] else "no"]
        print("| " + " | ".join(map(str, cells)) + " |")
        if VERBOSE:
            for y in r["rows"]:
                if y[2] > 1 and y[1] in "RA":
                    print("   ", *y[:5], y[5][:230])
    print()
    for side in ("old", "new"):
        for kind in ("code", "docs"):
            summary(f"{side} {kind}", [r for r in out if (r["side"], r["kind"]) == (side, kind)])
    levers(new := [r for r in out if r["side"] == "new"])
    summary("new, all", new)

main()
```

## For the dev cycle

1. **Roadmap, done:** "check whether the fix discipline cut review passes". Answer: it did not. Median three passes before and after; the self-made share is 63% to 82% for code loops, against a target of under 60%.
2. **A watch, for the first step of the lever.** Suggested text:
   - *Condition:* ten more merged build loops have the run pattern `1, 3, 3` and a pass 2 with no red row and no row whose Source names anything but the fact-check. To count them, set `START` in the script above to a0d06531 and `END` to main's tip, and read the line "pass 2 had no red and only fact-check rows".
   - *Met, and their third passes raised no red and at most two rows a critic rated Medium or higher:* file the brief in item 3.
   - *Otherwise:* drop the lever and record the count.
3. **Text for a later brief, only if that watch passes.** In `workflows/review-fix-loop.md`, under "Exit conditions": "A confirming pass that raised no red, and whose amber rows all come from the fact-check alone, is the loop's last: fix or acknowledge its rows, run the fix-drift check, and exit on condition 1. If a row's source is missing or unclear, run another pass." It needs a bats pin for the wording and an owner merge entry, since `workflows/` never self-merges.
4. **The two roadmap Ideas, with the counts found here:**
   - "Gate the core critics on what a loop pass's scope touches" would bear on 15 of 147 passes, because most loops now run one loop pass and then confirming passes, or two loop passes at most.
   - "A docs-only panel for docs-only scopes" should not skip security: it alone raised 72 of 371 rows in docs loops. Dropping only performance would lose 1 row, and most docs loops already skip it.
5. **The 12-01 doc's revisit trigger has probably fired.** It says that if the self-made share stays at or above 70% over the next five loops, reopen the light closing pass or look at the review side. The estimate is about 71%, and 55% to 76% on the first five code loops. This doc looked at the review side and names the lever above; it found no reason to reopen the closing pass.
