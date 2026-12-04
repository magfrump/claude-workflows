# Research: what retiring the self-improvement loop would lose, and the removal unit

Date: 2026-12-03. Brief: `docs/working/briefs/2026-12-03-retire-self-improvement-research.md`.
Branch: `docs/retire-self-improvement-research`. Every claim about code below was read at
commit `6a62a204` of `main` (the commit this research was dispatched at); line numbers are
at that commit.

The brief names this doc `docs/working/research-2026-12-03-retire-self-improvement.md`. The
build-loop gate (`scripts/build-loop.sh`) only lands a working doc that carries the brief's
full file stem, so this doc is
`docs/working/research-2026-12-03-retire-self-improvement-research.md` instead; the content
is what the brief asked for.

Failure-pattern grep: FP-008
Failure-pattern skip: the branch's fix commits correct this doc's own prose after review, with no code bug behind them, so none earns a library entry.

The grep of `docs/failure-patterns.md` (the repo's library of root-caused bugs) for removal,
deletion, orphan and self-improvement terms returned FP-008 ("dangling reference test failure
after removal": a test still pointed at a removed file). It applies directly to the removal
unit below: every cross-reference has to go in the same change, which is why section 3 lists
the edits as well as the deletions. FP-011 and FP-068 also matched on "orphan" and "deleted",
but describe worktree lifecycle bugs inside the loop itself, which the removal deletes.

## Motive and what "retire" means

The owner asked, on 2026-12-03 in the session that answered the threat-model walkthrough
(question Q-350, archived in `docs/working/questions-archive.md`; the retire request is a
separate "Plus:" item of that answer, which the roadmap files under risk R4), to retire
`scripts/self-improvement.sh`, expecting the dev cycle's brainstorm to cover its use cases.
That reverses decision-log row 57 (2026-09-27: "will be resumed, not retired", pending a trust
case, question Q-075). The loop is also the only self-mergeable script that starts headless
`claude -p` sessions with tools and write access (`scripts/lite-review.py` also runs
`claude -p`, but with no tools and an empty working directory), and it is dormant: the newest
round reports in the main checkout's gitignored archive (`docs/working/archive/`, files
prefixed with their archiving date, 2026-08-06) carry timestamps of 2026-06-23, and the
roadmap and the questions archive record the loop as dormant since.

The status quo (keep the loop, dormant) is a valid outcome under `docs/constraints.md` S5
(establish the motive first; deciding against a change is allowed). Section 2 says what would
be lost; the recommendation is in the last section.

## 1. What the loop does

The loop is `scripts/self-improvement.sh` (2052 lines) plus four libraries in `scripts/lib/`:
`si-functions.sh` (714), `si-input.sh` (204), `si-morning-summary.sh` (1678) and
`si-commit.sh` (129). One run does up to three rounds (`MAX_ROUNDS=3`, line 512); each round
runs the steps below in the main block (from line 450, guarded so tests can source the file).

| # | What it does | Where (file: function or step, line) |
|---|---|---|
| A | Refuses to start unless `main` is checked out and clean; makes the gitignored worktree and temp directories and checks git ignores them; cleans up worktrees, branches and child processes on any exit | `self-improvement.sh`: `require_clean_main` (`si-functions.sh:164`), `ensure_worktree_dir` (189), `cleanup` trap (70), `create_task_worktree` (157) |
| B | Takes the owner's steering before a run: feedback, priorities (with optional pre-committed hypotheses), off-limits topics and context from `docs/working/si-input.md`, and a `--seed-file` of starting ideas | `si-input.sh`: `parse_si_input` (26), `parse_si_priority_hypotheses` (135); main block lines 584-625 and argument parsing (lines 463-485) |
| C | Records which bats tests already fail on the base commit, so a task is charged only for failures it adds | main block lines 627-656; `tap_failing_names` (`si-functions.sh:613`) |
| D | Builds context from the previous round (approved and rejected tasks and why) for the next round's ideas | Step 0b, lines 664-728 |
| E | Idea generation: a headless session runs `workflows/divergent-design.md` over the repo and writes `docs/working/feature-ideas-round-N.md` | Step 1, `claude -p` at line 755 |
| F | Convergence detection: extracts the diagnosed problems, compares them with `docs/working/problem-history.json`, and stops the run when overlap passes `CONVERGENCE_THRESHOLD` (80%) | Step 1b, lines 841-950 (two `claude -p` calls, 875 and 933); `check_convergence_threshold` (`si-functions.sh:377`) |
| G | Task selection: a headless session turns the ideas into independent tasks (JSON with `files_touched` and a falsifiable hypothesis), validated against a schema; each task gets its lineage from earlier rounds | Step 2, `claude -p` at line 988; Step 2b, `validate_task_json` (`si-functions.sh:192`); `find_task_lineage` and `prepend_lineage_to_plan` (53, 100) |
| H | Implementation: one headless implementer per task, in parallel worktrees, following research-plan-implement; the loop commits each child's work for it, since the children have no Bash | Step 3, `claude -p` at line 1204; `si_commit_child_work` (`si-commit.sh:48`) |
| I | Validation gates per branch: 1a commits exist, 1b diff size cap, 1c files stay inside the declared scope, 1d critical files untouched, 1e bats tests (new failures only), 1f shellcheck on changed `.sh` files | Step 4, lines 1273-1444; `file_in_declared_scope` (432), `tap_new_failures` (`si-functions.sh:624`) |
| J | Self-eval gate (1g): runs the `self-eval` skill on each changed skill or workflow, on `HEAD` as a baseline and on the branch, and rejects a regression | lines 1445-1548, two `claude -p` calls (1476, 1493) |
| K | Code-review gate (1h): runs the `code-review` skill from the root-owned image copy, with a per-run nonce, fails closed on an error or unparseable verdict, cross-checks the rubric, and archives review artifacts to `docs/working/reviews/round-*/` (a local calibration corpus, question Q-036) | lines 1549-1760; `select_run_rubric` (383), `parse_code_review_red`, `count_rubric_red`, `code_review_gate_verdict` (`si-functions.sh:665-710`) |
| L | Merge: merges approved branches into `main`, with a headless session resolving conflicts and a kept branch when it cannot | Step 5, lines 1793-1889, `claude -p` at 1824; `merge_landed` (`si-functions.sh:183`) |
| M | Problem history: records which diagnosed problems the merged tasks solved, for item F | Step 4b, lines 1890-1943, `claude -p` at 1923 |
| N | Failure-pattern harvest: for merged `fix:` tasks, a headless session appends FP-NNN entries from their retro docs to `docs/failure-patterns.md` and commits | Step 5b, lines 1944-1993, `claude -p` at 1978 |
| O | Hypothesis log: appends each merged task's falsifiable hypothesis to `docs/working/hypothesis-log.md`, keyed by run id (decisions 010 and 012) | `append_approved_hypotheses` (`si-functions.sh:500`), called at line 1999; `si_default_run_id` (470) |
| P | Completed-tasks log and round reports: `completed-tasks.md`, `round-N-report.json`, `round-history.json`, a one-line round summary and gate statistics | Step 6, lines 2002-2026, round finalised at 2038; `init_round_log` to `finalize_round_log` (229-279), `print_round_summary` (300), `print_gate_stats` (`si-functions.sh:402`) |
| Q | Morning summary: `docs/working/morning-summary.md`, refreshed after every round, with an action block, failure modes, project state (category mix, open hypotheses, recurring maintenance debt, recent rejections, "broken pipelines"), what is new, gate statistics, a contrastive approved-versus-rejected pair (one more `claude -p`), and deferred hypothesis-evaluation questions whose preconditions a script checks | `generate_morning_summary` (`si-morning-summary.sh:90`), called from `finalize_round_log` (line 276); `_compute_contrastive_pair` (793, `claude -p` at 870), `_summary_deferred_evaluation` (961), `_evaluate_script_preconditions` (1418) |
| R | Cross-run memory: archives a finished run's working files under a run-id prefix | `scripts/archive-working-docs.sh` (run by hand; reads `docs/working/si-run-id.txt`) |
| S | Removal candidates: flags skills, workflows and guides whose hypotheses were refuted or expired, optionally with never-invoked items from the usage log, for the manual subtraction checklist | `scripts/flag-removal-candidates.sh` (sources `si-morning-summary.sh` for `_locate_log_col`), `guides/subtraction-checklist.md`; run by hand |
| T | Headless flag lore: `claude_headless_flags()` adds `--permission-mode acceptEdits` and one `--add-dir` per extra root, because headless sessions deny writes and confine reads by default and fail silently (decision-log row 24) | `self-improvement.sh:349`; its comment block at 325-348 holds the lore |

## 2. Coverage today

"Dev cycle" below is `skills/dev-cycle/SKILL.md`; a "build loop" is the subagent its step 10
dispatches on one brief, which runs research-plan-implement and `workflows/pr-prep.md`, and
whose branch `scripts/build-loop.sh --check` gates before step 7 (collect) merges it with
`build-loop.sh --merge`; step 9 lands only the cycle's own record.

| # | Loop capability | Covered today by | Gap, and what losing it costs the owner |
|---|---|---|---|
| A | Clean start, worktree setup, cleanup | Dev cycle step 1 (health checkout, merged-branch cleanup) and `build-loop.sh --worktree-base` | None |
| B | Owner steering (feedback, priorities, off-limits, seeds) | Owner answer files under `docs/human-author/` and question answers; brainstorm trigger "the user asks" (step 5); `docs/constraints.md` hard lines; `Self-merge never:` globs in `docs/dev-cycle.md` | Off-limits is now a merge rule (never self-merged) or a constraint, not an idea filter. No cost found |
| C | Test baseline | Step 1's health check on `main` reports pre-existing failures; each build loop runs the tests its brief names | None |
| D | Prior-round context | The roadmap's Done and Ideas sections and the cycle records in `docs/working/cycles/` | None |
| E | Idea generation | Step 5 (brainstorm, 3-8 ideas, each with a signal) plus "seeding is always on" into `docs/working/idea-log.md`; a 3+-option choice goes to divergent design | None. The brainstorm is conditional (runs on its triggers), where the loop ran every round |
| F | Convergence detection | Step 5's triggers (an unchanged Now is no new signal) and the rule that every idea names a signal | No overlap metric, but nothing reads one. No cost found |
| G | Task selection and schema check | Step 6 (roadmap) and step 8 (build briefs with a `Paths:` line, the analogue of `files_touched`); `build-loop.sh --check` validates a brief | None |
| H | Implementation | Step 10 dispatches build loops into their own worktrees | None. A build loop commits for itself, so the commit helper (`si-commit.sh`) has no counterpart need |
| I | Gates 1a-1f | `build-loop.sh --check` (commits, `Paths:` and the self-merge floor for scope and critical files, the failure-pattern rule), pr-prep step 1a's 400-line size cap, the tests the brief names, and `scripts/health-check.sh` (its check 6 runs shellcheck on every `.sh` file) | None |
| J | Self-eval gate | pr-prep step 3a runs `/self-eval` on new or changed skills and workflows | Pr-prep has no baseline-versus-branch comparison. Small: the rubric scores are recorded per run in `docs/reviews/self-eval-*.md` |
| K | Code-review gate | pr-prep's review-fix loop runs `/code-review` every pass, and the gate quotes the rubric (`skills/code-review/references/rubric.md`) in the merge record | The local rubric archive (`docs/working/reviews/round-*/`) stops growing; build loops commit their rubrics under `docs/reviews/`, which is a larger corpus. One difference: the loop's gate ran the review itself, with a nonce, and failed closed; in a build loop the loop's own session writes the rubric and the gate reads it in advisory mode. Under `docs/constraints.md` S1 (gates defend against honest slips, not a hostile loop) an honest skip still shows as a missing rubric, so no cost found |
| L | Merge | Step 7 (collect, `build-loop.sh --merge`); a conflicting branch merges `main` itself or stops | None |
| M | Problem history | Roadmap Done | None |
| N | Failure-pattern harvest | pr-prep Step 0's advisory and the gate's rule that `fix(...)` commits carry a new FP-NNN entry or a `Failure-pattern skip:` line | None |
| O | Hypothesis log | Partly: decision records' revisit triggers (step 2), step 4's claim spot-check on sampled merges, and `docs/constraints.md` S6 (a benefit needs an observable that could come out negative) | **Partial gap.** No step records a per-change falsifiable hypothesis and later asks whether it held. Decision 012's own note (2026-09-21, Q-038) already says nothing consumes the loop's round claims |
| P | Completed-tasks log, round reports | Cycle records and the weekly digest (`docs/working/weekly/`) | None |
| Q | Morning summary | The cycle's final message, `docs/working/questions.md` entries and the weekly digest | The deferred hypothesis-evaluation questions (item O's consumer) and the "recurring maintenance debt" view have no counterpart. The rest has one. Same cost as O |
| R | Cross-run archive | Nothing needs it: step 1 lists merged working docs and says not to run `archive-working-docs.sh`, and done briefs move to `docs/working/briefs/closed/` | None |
| S | Removal candidates | Partly: the "remove this step" rule in step 4 (one step), the `tech-debt-triage` skill on request, and a deep audit (step 4b) | **Gap.** No step runs an evidence-driven subtraction pass. Its main input, the hypothesis log, is fed only by the loop, so the gap exists already while the loop is dormant |
| T | Headless flag lore | The two other headless callers carry their own flags: `scripts/lite-review.py` (no tools, an empty cwd, its own no-`--bare` and JSON-envelope notes) and the skill-eval runner `test/skills/generate-reports.bash` (read tools plus web search and fetch granted by `--allowedTools`, in a temp directory) | The `acceptEdits` and `--add-dir` lore lives mainly in the function's comment (decision-log row 24 and `docs/thoughts/code-review-evaluation-state.md` line 182 record parts of it as history); section 4 moves it into the `CLAUDE.md` rule |

Two use cases have no full home: **O and Q's deferred outcome questions** (asking, some time
after a change merged, whether its stated hypothesis held) and **S** (a periodic,
evidence-driven list of things to remove). Neither has run since the loop went dormant
(newest archived round report, timestamped 2026-06-23), so retiring the loop does not take away something the
owner gets today; it removes the code that could restart them.

## 3. The removal unit

### Checked list of paths

The roadmap's starting set, checked with `rg` across tracked files (excluding `archive/`,
`runs/`, `docs/reviews/` and dated working docs, which are history), with corrections marked.

**Delete (whole files).**

| Path | Lines | Note |
|---|---|---|
| `scripts/self-improvement.sh` | 2052 | |
| `scripts/lib/si-functions.sh`, `si-input.sh`, `si-morning-summary.sh`, `si-commit.sh` | 2725 | gate code (see below) |
| Tests that only exercise the loop: `test/append-approved-hypotheses.bats`, `claude-headless-flags.bats`, `code-review-gate.bats`, `convergence-detection.bats`, `function-inventory.bats`, `merge-safety.bats`, `morning-summary-clusters.bats`, `morning-summary-generate.bats`, `parse-si-priority-hypotheses.bats`, `precondition-gate.bats`, `round-log-functions.bats`, `rubric-selection.bats`, `si-clean-state.bats`, `si-commit-child-work.bats`, `si-input-parse-comments.bats`, `test-baseline-gate.bats`, `validate-task-json.bats`, `worktree-cleanup-functions.bats`, `test/scripts/self-improvement-clean-state.bats`, `test/scripts/self-improvement-smoke.bats` | 4408 | 20 files |
| `scripts/flag-removal-candidates.sh` and `test/scripts/flag-removal-candidates.bats` | 383 | **Correction:** the roadmap lists it to edit; it sources `si-morning-summary.sh` and reads the loop-fed hypothesis log, so it goes |
| `scripts/archive-working-docs.sh` and `test/scripts/archive-working-docs.bats` | 414 | It exists only for the loop's runs; the dev cycle says not to run it |
| `guides/validation-gates.md` | 280 | Documents gates 1a-1h only |
| `guides/subtraction-checklist.md` | 146 | Its procedure starts "after each self-improvement round" and greps the loop-fed hypothesis log; `flag-removal-candidates.sh` automates its evidence sources and points back to it |
| **Added:** `test/q125-verify-check.bats` and `docs/working/q125-verify-check.sh` | 219 (+266 under `docs/`) | The check file sources `self-improvement.sh` for `claude_headless_flags`, the function's only caller outside the loop. It served the Q-125 sandbox's live run; that sandbox was rolled back and not pursued (decision-log row 88) |

**Edit.**

| Path | Change | Approx. lines |
|---|---|---|
| `CLAUDE.md` line 10 | The rule rewording in section 4 | 2 |
| `scripts/health-check.sh` | **Added:** remove check 10, "Feature integration (si-functions.sh)" (lines 721-799, not 800, which is check 11's banner; its header line 60 and its call at 1189); left alone it would warn "not found, skipping" on every run | 85 |
| `test/scripts/health-check.bats` | **Added:** drop the "gate 10" case (lines 500-511) | 13 |
| `test/hermeticity-lint.bats` | **Added:** three of the four real-tree anchors (lines 868-914, comment block included) pin `self-improvement.sh` and `si-morning-summary.sh` as the tree's known `claude` call sites, and the fourth's comment rests on them; repoint them to a network-capable call site that remains (decide which by running `scripts/hermeticity-lint --root . --closure` on the branch). At least one positive real-tree `spawns:` anchor and one stub-recognized anchor must survive: dropping them would leave the lint green whether or not it sees anything, the blind spot behind commit 4d39475. One surviving positive anchor must be *indirect* (a test reaching `claude` through a sourced or run script, the shape of 4d39475). The final security review ran the lint's closure over every `.bats` file and found that only the two deleted scripts give that shape today (`test/skills/generate-reports.bash` is in no closure, because its test copies it by a `$REPO_ROOT/...` path the lint does not follow), so the removal unit must supply one, for example by teaching the lint that path | ~45 |
| `test/cc-isolated-functions.bats` | **Added:** drop the five "Gate 1h" cases (lines 1014-1056), which grep `self-improvement.sh` | ~43 |
| `test/skills/code-review-factcheck-replication.bats` | **Added:** the case at line 109 skips when the script is absent (line 120), which `CLAUDE.md` forbids; drop the gate half of the case, keep the merge-spec half | ~20 |
| `test/guides-paste-check.py` and `test/guides-paste-check.bats` | **Added:** they list blocks from the two deleted guides (lines 84, 87; bats 24, 194) | ~10 |
| `test/scripts/utility-smoke.bats` | **Added:** drop the `archive-working-docs.sh` case (lines 8-16) | 9 |
| `skills/code-review/SKILL.md` line 620 | Drop the sentence that `self-improvement.sh` reads the fact-check report's field names | ~3 |
| `skills/dev-cycle/SKILL.md` lines 547-549 | **Added:** drop the "do not run `archive-working-docs.sh`" clause | ~3 |
| `workflows/divergent-design.md` lines 319, 336, 341, 344, 346, 419, 420, 445, 611 | Reword the "SI loop" examples of a non-interactive or multi-round run (Path C and the round claim) and the note about the loop's gitignored round output | ~18 |
| **Added:** `patterns/requesting-user-input.md` line 93 | The same "Path C (SI loop / overnight)" wording as `workflows/divergent-design.md` | ~2 |
| **Added:** `scripts/health-check.sh` lines 482-483 | A comment explaining a skip by the loop's nested worktrees; keep the skip, reword the reason | ~2 |
| **Added:** `docs/thoughts/code-review-evaluation-state.md` lines 8, 31, 172, 182, 184, 384, `docs/spikes/invocation-logger-hook-point.md` lines 11, 19, 27, 55 | Their "Relevant paths" lines (8, 19) and body text name loop files. Both docs are already marked stale by the health check's freshness check (check 11); a deleted path in a "Relevant paths" line can never be re-verified, so drop it, and note the loop's removal in the body | (under `docs/`) |
| **Added:** `guides/devcontainer-setup.md` line 435 | The "SI loop / cron" overnight-run caveat; drop the loop, keep the cron caveat if decision 015's trigger still needs it | ~2 |
| `guides/README.md` lines 23, 25 | Drop the two deleted guides | 2 |
| `guides/cross-project-setup.md` lines 42-46 | Drop the loop and the deleted guides from the "do not copy" list | ~4 |
| `scripts/hermeticity/adapters/bash.json` line 24 | The closure comment's incident (commit 4d39475) can stay as history; reword "held" to past tense only if the reviewer asks | 0-2 |
| `scripts/skill-usage-report.sh` line 104, `test/scripts/skill-paths.bats` line 5, `hooks/log-usage.sh` line 17 | **Added:** comments naming the deleted files | ~6 |
| `.shellcheckrc` lines 6-11 | **Added:** the SC1091 suppression's stated reason is the loop's worktrees; reword or keep the suppression with a true reason | ~5 |
| `docs/decisions/log.md` | A new row superseding decisions 005 and 020, log row 57, and log row 24's clause that one helper in `self-improvement.sh` builds the flags (its lesson about silent headless failures stays in force through the reworded rule), noting that decisions 008, 010 and 012 lose the loop they describe | (under `docs/`) |

**Leave alone.** `.gitignore` lines 15-33 (the loop's local files still sit in the main
checkout; dropping the ignore rules would make them one `git add -A` from a commit);
`hooks/guard-trusted-writes.py` lines 262-263 (accurate history);
`devcontainer-config/Dockerfile` line 3 (an accurate history comment naming the "SI loop"
in decision 015's package list; a comment-only edit would pass the live-verify hook without
a trailer, but buys nothing); `guides/test-hermeticity.md` line 30 (the 4d39475 incident's
history, like `bash.json` line 24); `devcontainer-config/link-claude-home.sh` line 26 and
`skills/code-review/SKILL.md` line 510 (they name "Gate 1h" as a class of problem or a
contract; line 510 goes with line 620 if the removal rewords that contract);
`docs/working/canon-issue-ledger.md` and its `.csv` twin (a review-canon record);
`docs/working/research-build-loop-handoff.md` line 44 (another loop's paused working doc); `docs/constraints.md` H4's
success line (its `rg` for `claude_headless_flags` keeps printing nothing, and the file is the
owner's); `test/scripts/board.bats` line 231 (a pattern that stays true); decision records
005-020 themselves (superseded by the log row, not rewritten) and the later records that
name Gate 1h or commit 4d39475 as history (017, 022 lines 66-67, 028 line 102, 033 line 67);
`test/hermeticity-lint.bats` line 466 (a comment naming the 4d39475 incident file); `docs/roadmap.md` and the
cycle's files (the dev cycle's own), including `docs/working/idea-log.md` line 318, an
Idea about the loop's commit helper and gate 1a that the removal makes moot like section 5's.

**For the dev cycle, not the unit.** `docs/dev-cycle.md` lists the loop's
`docs/working/feature-ideas*.md` files as a brainstorm idea source (line 89), and its line 82
explains why that source is allowed. The files stay on disk,
so the row keeps working as a historical backlog; whether to drop it is the owner's settings
file. And `scripts/skill-usage-report.sh` loses its only scripted caller with
`flag-removal-candidates.sh` (it keeps its own tests and can still be run by hand); that is a
possible roadmap Idea under `docs/constraints.md` S6 (a script needs a call site something
runs), not part of this unit.

### Which paths need a merge entry

Under the self-merge floor (`floor` in `scripts/lib/dev-cycle-read.sh:1090`), the unit
touches:

- **gate code:** `scripts/lib/si-*.sh` (the gate-code pattern covers everything under
  `scripts/lib/`) and `skills/dev-cycle/SKILL.md`;
- **`workflows/`:** `workflows/divergent-design.md` (refused by the `Self-merge never:` line
  in `docs/dev-cycle.md`, not by `floor`);
- **instruction files:** `CLAUDE.md`, `skills/code-review/SKILL.md` and
  `skills/dev-cycle/SKILL.md` (the floor counts every `SKILL.md` as one, and reports
  `skills/dev-cycle/SKILL.md` under this word before its gate-code one);
- **dot paths:** `.shellcheckrc`;
- **`docs/decisions/`:** `docs/decisions/log.md`;
- **another loop's working doc:** `docs/working/q125-verify-check.sh`.

So the unit is a review-policy brief with a merge entry, as the roadmap item expected.

### Size against the cap

Pr-prep step 1a caps a review unit at about 400 changed code lines, counted outside `docs/`,
with deleted lines counting in full (the owner's 2026-09-28 decision, decision-log row 62).
The deletions above come to about 10,600 counted lines (2052 + 2725 + 4408 + 383 + 414 + 280
+ 146 + 219) and the edits to about 280. A split cannot get under the cap: the script alone
is 2052 lines and cannot be deleted in parts while the tests that source it stay green. **The
unit needs the owner's size-cap waiver** (step 1a: only the user can waive), as Q-095,
Q-113 and Q-114 granted before. The review can still be bounded: the "Reviewer's path"
section names the ~280 edited lines as the part to read, and the deletions are checked
mechanically (`git diff --stat --diff-filter=D main...HEAD` lists only the paths above, and
an `rg` for the deleted names and for "SI loop" finds only history and the references the
"Leave alone" list keeps on purpose). That sweep must be re-run by the removal brief with `git grep`, not `rg`
(plain `rg` skips tracked files that `.gitignore` matches, such as `docs/working/research-*.md`), and not
taken from this list: a first fact-check of this doc found six references its own sweep
had missed (now listed above).

### Design choices (divergent design, seeded with `docs/constraints.md` and the brief)

- **Unit shape** (three options: one waived unit; two units, the ~280 edited lines first under
  the cap and the whole-file deletions second under a waiver; many stacked units). Many units
  fail outright (one file is over the cap). Two units cost a second review run and a second
  merge entry (S2: cost scales by passes; S10: spend the owner's attention last) and buy
  nothing, because both halves need a merge entry anyway and the waiver is needed either way.
  **Path A: one unit**, one `git revert` undoes it (S8).
- **Where the `CLAUDE.md` rule goes** (three options): see section 4. **Path A: reword.**
- **`flag-removal-candidates.sh`**: delete or rewire to a new feed. Two options, one line:
  without the loop it has no input, and a new feed is a new feature for its own brief; delete.
- **`archive-working-docs.sh`**: delete or keep. Two options: it has no use without the loop
  (S6); delete.
- **The hermeticity anchors**: which surviving call site to repoint them to is left to the
  removal brief, because choosing needs a lint run this research brief does not allow;
  dropping them is not an option (see the edit table).

## 4. The `CLAUDE.md` rule

Today (`CLAUDE.md` line 10): "Headless `claude -p` is built by `claude_headless_flags()`
(`scripts/self-improvement.sh`). Never pass `--bare`, which drops subscription auth. Judge a
run by its JSON envelope (`is_error`, `num_turns`), not its exit code (log rows 24, 37)."

`rg -n claude_headless_flags` over tracked files finds the definition and seven call sites in
`self-improvement.sh`, its tests, one grep pattern in `test/scripts/board.bats` (which asserts
the board does *not* call it), the success line of `docs/constraints.md` H4 (same), and one
more caller: `docs/working/q125-verify-check.sh`, which sources the script to get the flags,
and which the unit deletes (the `rg` also lists `CLAUDE.md`, the decision log, the roadmap
and history files, which only name it). Two headless callers remain, and neither uses the
function: `scripts/lite-review.py` builds its own argv (`--tools ""`, an empty cwd) and the
skill-eval runner `test/skills/generate-reports.bash` grants read tools and web search and
fetch (`--allowedTools`), denies Bash in its deny-record fixtures, and runs in a temp directory
(`test/skills/generate-reports.bash:225-289`). It checks `is_error` only in transcript mode
and otherwise judges a run by exit code (lines 291, 302-311), a gap in the eval harness the
rule's last sentence names, not a control this removal touches.

Three options: move the function to a new home (say `scripts/lib/claude-headless.sh`), reword
the rule, or delete the rule. A moved function would have no caller, which S6 rules out. A
deleted rule would lose the `--bare` lesson the owner's memory and log row 37 record, and the
silent-failure lore of row 24. Rewording keeps both at one line and is the only option that
survives; **Path A**. Proposed wording, replacing line 10:

> - A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) never passes `--bare`, which drops subscription auth, and gets the least access it needs: `--tools ""` and an empty cwd when it needs no tools; a `--tools` list with no write tool, in a temp directory, when it only reads; `--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable. `--allowedTools` grants count too, and a web tool is network egress. A missing flag fails silently. A call that asks for JSON output is judged by its envelope (`is_error`, `subtype`), not its exit code (log rows 24, 37).

That is one line in, one line out of always-loaded context (S2 allows up to about 30). The
"treated as writable" clause follows the security review of this doc, which judged (at medium
confidence, without running the CLI) that an added directory gets the same edit approval as
the cwd under acceptEdits; the loop's one added directory, the root-owned
`/opt/claude-workflows`, hid this. The clause is the conservative reading either way, and the
removal brief can confirm it with a host check.

## 5. The roadmap Idea about the commit helper

The Idea "The commit helper can commit a tree the tests did not see" concerns
`si_commit_child_work` (`scripts/lib/si-commit.sh`), which commits an implementer child's
worktree, and the loop's Gate 1e, which tests that worktree. Both exist only in the loop:
`rg` finds no other caller of `si-commit.sh`, and build loops commit their own work. **The
removal makes the Idea moot**; the removal unit's merge can close it on the roadmap.

## 6. Code fact-check

Reviewed under the build loop's review-fix loop (`/code-review`, which runs the
`code-fact-check` skill first, plus the security critic). The rubric is
`docs/reviews/code-review-rubric-2026-12-03-retire-self-improvement-research.md`.

The first pass (one fact-check run, 21 claims) found 13 claims right, 5 slightly off and 3
wrong. The three wrong ones: the newest round report was dated by its archive prefix rather
than its own timestamp; the loop was called the only self-mergeable script that starts
headless `claude -p`, missing `scripts/lite-review.py`; and the removal list missed six live
references. The security critic added two: the hermeticity-lint anchors could have been
dropped rather than repointed, and the proposed rule treated `--add-dir` as read-only. All
were corrected in this doc; the inventory (section 1), the gap analysis (section 2), the
size arithmetic and section 5 held.

The second pass (three independent fact-check runs) found two more errors: build-loop
branches merge in dev-cycle step 7, not step 9 (two of the three runs); and (all three) `test/skills/generate-reports.bash` is a
second headless `claude -p` caller the removal keeps, so the proposed rule's "today only
`scripts/lite-review.py`" was false and its access ladder lacked the read-only case. It also
corrected the Dockerfile reason (a comment-only edit needs no trailer), check 10's line range,
the freshness reason for the two docs (both are already stale), a seventeen-not-eighteen
count, and added a few history references to the "leave alone" list. All were corrected.

The third and final pass (three fact-check runs and the security critic) found that the
rule's envelope clause did not fit `test/skills/generate-reports.bash`, which asks for no
JSON in its default mode and judges by exit code, so the clause now covers only calls that
ask for JSON output; that the subtraction checklist does not itself run
`flag-removal-candidates.sh`; and a few more history references. The security critic asked
that one surviving lint anchor be indirect (the shape of the 4d39475 incident), since no
surviving script gives that shape today, and that the rule count `--allowedTools` grants,
web tools as network egress. All were corrected; the review loop stopped at its third and
last allowed pass, so these final fixes were not re-reviewed.

## For the dev cycle

**Recommendation.** Retire the loop as one removal unit with a merge entry and a size-cap
waiver. Of the twenty things it does (rows A to T), seventeen have a home in the dev
cycle, the build loop gate or pr-prep (rows J and K with the small differences the table
records). Three rows (O, Q and S) describe two use cases that
have none: asking later whether a merged change's hypothesis held (the
hypothesis log and the morning summary's deferred questions), and a periodic,
evidence-driven list of removal candidates. Neither has run since the loop went dormant
(newest archived round report, timestamped 2026-06-23), so retiring costs nothing the owner gets today; it
removes the code that could restart them, which a later brief could rebuild inside the dev
cycle if the owner wants either. Because both are uncovered, the question below goes to the
owner before the removal brief is written.

**The removal unit.** Section 3: delete the script, its four libraries, 20 loop-only test
files, `flag-removal-candidates.sh`, `archive-working-docs.sh`, the two loop guides and the
Q-125 check pair; edit about 25 files to drop references (among them several missing from
the roadmap's list: `scripts/health-check.sh`'s check 10, the hermeticity anchors, the Gate 1h
cases in `test/cc-isolated-functions.bats`, the guides paste check and
`skills/dev-cycle/SKILL.md`); reword `CLAUDE.md` line 10 as in section 4; add a decision-log
row superseding decisions 005 and 020, log row 57 and log row 24's single-helper clause. About 10,600 counted deleted
lines and 280 edited: it needs a merge entry (gate code, a workflow,
instruction files, a dot path, the decision log) and the owner's size-cap waiver.

**Owner question (one decision).** Retire the self-improvement loop now, knowing two of its
use cases have no other home?

Why it is the owner's: the owner asked to retire it on the premise that the dev cycle covers
its use cases, and this research found two it does not. Use case 1 is the outcome check: a
merged change states a falsifiable hypothesis, and weeks later the owner is asked whether it
held. Use case 2 is the subtraction pass: a list of skills or guides whose hypotheses failed
or which nobody uses, as removal candidates. Neither has run since June 2026. Option 1
also needs a waiver of the ~400-line review cap (pr-prep step 1a), because the deletion is
about 10,600 lines and cannot be split under it.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Retire, accept the two gaps** (pick) | Brief the removal unit as above | Grant the size waiver; review one merge entry (~280 edited lines) | You want an outcome check later: a new dev-cycle brief, no old code to revive |
| **[2] Retire, then port the two gaps** | Same unit, and two roadmap Ideas: an outcome check in the claim spot-check (step 4), a subtraction pass at the deep audit | As [1], plus reviewing two later briefs | Two new mechanisms for uses idle since June 2026 |
| **[3] Keep it dormant** | No removal; the `CLAUDE.md` rule and the loop stay | None now | Its tests and hardening keep costing loop time; row 57 stands |

Tiebreaker for the pick: S5 (motive first) and S6 (a step that cannot run is removed, not kept
as optional); both gaps are already idle, so [1] loses nothing in use.
