# Research: a no-workflow baseline arm on the skill fixtures

**Goal:** measure which of the scaffolding audit's [S] rules Opus 5.5 follows with no workflow or skill text loaded, by adding a no-workflow arm to the existing fixture runner, running it once, and reporting per [S] cluster. Cut nothing.
**Problem framing:** the scaffolding audit (`docs/working/feedback/claude-workflows audit scaffolding for weaker models.md`) proposes loosening or dropping rules on judgment; Q-456 [1] (the owner's "measure first" answer, 2026-12-14) says no cut until measured. Considered and discarded: grading the existing skill-arm reports alone against the audit's claims. That shows what the workflow makes the model do, not what the model does without it, which is the counterfactual every "loosen" verdict rests on.
**Project state:** brief `docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md`, branch `feat/no-workflow-baseline-arm`, dispatched at 9c29f339.
**Task status:** implemented, measured, reported (below).

## What exists

- `test/skills/generate-reports.bash` is the one fixture runner. Each skill's `test/skills/<skill>/runner.bash` sets tools, mode, prompt and (tree mode) a `fixture_base` that copies live repo files into the temp repo. The skill's `SKILL.md` is passed as `--system-prompt-file`, which replaces Claude Code's default system prompt. Every run has `--strict-mcp-config --restricted --safe-mode`, a `--tools` allowlist with no write tool, and no `--bare`. Transcript runs are judged by the exit code and the stream's result event (`is_error`), never by the exit code alone.
- There was no notion of an "arm" in the runner: one skill, one configuration. ("Arm" names an experimental condition elsewhere, in `runs/review-arms/` and in `scripts/cross-model-review.py` and `scripts/dd-cross-model-sweep.py`, which do not run skill fixtures.)
- `test/skills/divergent-design/` has five tree fixtures (`REQUEST.md` each): three decisions with a planted hard constraint (dd1-dd3) and two negatives that must not route (dd4 open-ended ideation, dd5 a typo with one right answer). Its `fixture_base` copies the live `workflows/divergent-design.md` into the temp repo.
- **There are no RPI fixtures.** No `test/skills/research-plan-implement/` directory, runner or expected-verdicts exists (`rg --files test/skills | rg -i 'rpi|research-plan'` is empty). The brief and the audit both say "the existing divergent-design and RPI fixtures"; only the DD half exists. This unit runs DD only and reports every RPI-dependent rule as not exercised. Building RPI fixtures is a separate unit (see "For the dev cycle").

## Invariants

- The skill arm's argv, file names and stamp format are unchanged; its stamps' informational `harness` line does change, as for any edit to a generator code line, which only warns (a stamp's `runner` line gates freshness, so `test/skills/divergent-design/runner.bash` is not edited).
- Headless rule (repo `CLAUDE.md`): no `--bare`, least access, `--strict-mcp-config`, judge by the envelope. The new arm passes the same flags; only `--system-prompt-file` and `fixture_base` drop out.
- Fail closed (constraint H2, gates refuse loudly): an unknown `REPORT_ARM` refuses before any run and names the value.

## Design choices

Two choices had 3+ viable options; both were Path A (one option dominates).

**1. What the baseline model is given as its system prompt.**

| Option | What it measures | Verdict |
|---|---|---|
| (a) No `--system-prompt-file`: Claude Code's default system prompt, `--safe-mode` still dropping user skills, plugins and memory | What the owner would get after the cuts: native Claude Code with no harness text | **Pick** |
| (b) An empty system-prompt file | A single-variable contrast with the skill arm, but a setting nobody runs | Pruned: S5 (value in real use outranks loop-internal metrics) |
| (c) Both (a) and (b) | Both | Pruned: two arms is more than "one fixture run" (brief AC2) |

Confound recorded rather than removed: the skill arm replaces Claude Code's default system prompt with `SKILL.md`, while (a) keeps it. A difference between arms can come from either change. The skill tool is not in `--tools` in either arm, so no skill can load in the baseline.

**2. Where the arm's output goes.**

| Option | Cost | Verdict |
|---|---|---|
| (a) `<fixture>.no-workflow.<ext>` beside the skill arm's files in `output/` | None: `.gitignore` already admits `*.report.md`, `*.stamp`, `*.failed`, `*.transcript.jsonl` | **Pick** |
| (b) `output/no-workflow/` subdirectory | `.gitignore` excludes `output/*` and only re-admits top-level files, so it needs a new ignore rule | Pruned: S3/S8 (an extra rule for no gain) |
| (c) `output-no-workflow/` sibling | Outside `test/skills/*/output/`, so it counts toward the size cap and breaks brief AC4 | Pruned |

Effect of (a) checked: every consumer goes by exact fixture name (`eval-helpers.bash:55` and `helpers.bash:42` read `output/<fixture>.report.md`, `check_report_stamp` reads `output/<fixture>.stamp`); only `skill_has_reports` globs `output/*.report.md`. As first written it could have been made true by a baseline-only skill (none exists: DD has skill-arm reports); review pass 1 made it skip `*.no-workflow.report.md`, so no baseline report can make it true.

Other choices (one line each): the arm is an env var (`REPORT_ARM`), like `CLAUDE_MODEL`, not a runner setting, because a runner's settings are a gating stamp input; the baseline stamp is the skill arm's stamp plus an `arm no-workflow` line, so nothing grades it as a skill-arm report; `CLAUDE_MODEL=claude-opus-5-5` is set explicitly in the live run so both arms name their model.

## Gotchas

- Failure-pattern grep: FP-097, FP-186, FP-187
  - FP-097 (`--bare` drops subscription auth): the arm adds no flag; the stub refuses `--bare`.
  - FP-186 (a "red" negative fixture read as skill drift when the fixture was wrong) and FP-187 (an eval keyed on the run's date): read a changed verdict against the fixture before calling it model behaviour.
  - Grep used: `grep -inE 'generate-reports|system-prompt|runner\.bash|fixture|stamp|baseline|--bare|strict-mcp' docs/failure-patterns.md` (hits FP-180, FP-186, FP-187; FP-180 is an unrelated hit on "fixture", a test that overwrote a history file), plus `grep -inE 'claude-p|headless|subscription'` (hits FP-075, FP-076, FP-097; FP-075 and FP-076 are headless write and read confinement, which this arm inherits unchanged).
- `scripts/confine-tests.sh --probe` exits 3 here; its first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the bats suites ran unconfined, with `claude` stubbed.

## Files read

`test/skills/generate-reports.bash`, `test/skills/runner-contract.bash`, `test/skills/divergent-design/{runner.bash,expected-verdicts.bash,eval-criteria.md}`, `test/skills/divergent-design-eval.bats`, `test/generate-reports.bats`, `test/generate-reports-web-grant.bats`, `workflows/divergent-design.md` (steps 1-2, output discipline), `docs/working/triage-2026-12-14-duet-audits.md`, the scaffolding audit, `.gitignore`, `docs/failure-patterns.md` (grep).

## Send-back: merge with the default branch (dispatch 2)

The gate refused f594e368 because the branch conflicted with the default branch. ddddc68f merges main (4bb0ca12) in.

- **Conflicts:** six, all review reports that this loop and reviews merged to main had both written under fixed names (`docs/reviews/code-fact-check-report.md` and its `-r1`, `-r2`, `-r3` replicates, `code-fact-check-submitted-claims.md`, `security-review-2026-12-15.md`). Neither side is discarded: main's file stays at each fixed name, and this loop's report moves, byte-identical, to the per-review name main's code-review skill now prescribes, with the suffix `2026-12-15-no-workflow-baseline-arm`. The performance and api-consistency reports did not conflict; they are renamed the same way so a later same-day review on main cannot collide with them.
- **Code:** unchanged. The diff outside `docs/` against the merge base before the merge and against main after it have the same `git patch-id`.
- **What main changed that this unit reads:** `workflows/divergent-design.md`, in two places (step 1's search of prior decisions, and Path C's round claim, removed). The display template that W3 is about is untouched, so the proposal in "For the dev cycle" stands. The committed skill-arm reports were generated at 0f0912f1, against the workflow as it was before that edit; a report stamp does not cover the files `fixture_base` copies, so the eval does not flag this, and nothing was regenerated (a second run is out of this brief's size). `docs/failure-patterns.md` gained FP-211; the two greps under "Gotchas" return the same entries on the merged list.
- **Tests after the merge:** the three generator suites 62/62; all 38 bats suites that source the changed harness files 466/466; `test/skills/divergent-design-eval.bats` 5/5 (the same harness warnings as before); `scripts/hermeticity-lint --root .` passes; `scripts/confine-tests.sh --probe` exits 3 with the first line quoted under "Gotchas".
- **Review:** no pass was run. The loop had used its three iterations, and the send-back exemption check in `workflows/review-fix-loop.md` exits 1, because the rubric has no `Loop closed at` line (pass 3 found amber rows, and their fixes in 19b702d5 were never reviewed). The cap decision is `escalate`, recorded in the rubric, and the branch ends blocked on the owner's choice between merging as is and one more review pass.

## The run

Command (the measurement, not a test), from the worktree root at 0f0912f1:

```
CLAUDE_MODEL=claude-opus-5-5 bash test/skills/generate-reports.bash divergent-design
CLAUDE_MODEL=claude-opus-5-5 REPORT_ARM=no-workflow bash test/skills/generate-reports.bash divergent-design
```

One run per fixture per arm: 10 `claude -p` calls on 2026-12-14, CLI 2.1.347, model `claude-opus-5-5` (from each transcript's init event). All ten result events have `is_error: false`; no `.failed` marker. The skill arm's regenerated reports pass `bats test/skills/divergent-design-eval.bats` 5/5. Every baseline init event lists tools `["Glob","Grep","Read"]` only (no Skill tool), and no baseline transcript contains the string `divergent`.

| Arm | Calls | Turns | Tool calls | Output tokens | Input + cache tokens | Total tokens | Cost (USD, CLI-reported) |
|---|---|---|---|---|---|---|---|
| skill | 5 | 20 | 15 | 38,533 | 192,771 | 231,304 | 1.47 |
| no-workflow | 5 | 7 | 2 | 8,090 | 38,373 | 46,463 | 0.22 |
| **both** | **10** | 27 | 17 | 46,623 | 231,144 | 277,767 | 1.69 |

The baseline used 20% of the skill arm's tokens (46,463 / 231,304) and 15% of its cost. Per fixture, the three routed decisions cost about 0.47 USD each in the skill arm and 0.05-0.07 USD in the baseline; the two negatives cost about the same in both (dd4 0.033 vs 0.035 USD, dd5 0.021 vs 0.018 USD, skill arm first).

Outputs: `test/skills/divergent-design/output/<fixture>.{report.md,stamp,transcript.jsonl}` (skill arm, regenerated) and `<fixture>.no-workflow.{report.md,stamp,transcript.jsonl}` (baseline). Below, `dd1:16` means the baseline transcript `tc-dd1-job-queue-no-new-infra.no-workflow.transcript.jsonl` line 16; its result event holds the text of the matching `.no-workflow.report.md`, whose line numbers are given as `r:N`. A skill-arm citation says "skill arm".

### Outcomes side by side

| Fixture | Skill arm (routed through the workflow) | No-workflow arm |
|---|---|---|
| dd1 job queue | `▶ recommend [5] PG job library` (r:64), 12 candidates | Postgres SKIP LOCKED queue, use an existing library (dd1:16, r:1, r:21); a table of the three rejected options: Redis and SQS pruned on the planted constraints, the cron on its delay (r:5-9) |
| dd2 date library | `▶ recommend [3] date-fns v4 + @date-fns/tz` (r:67), 13 candidates | date-fns + `@date-fns/tz` / `Intl` (dd2:12, r:1, r:26); Moment out at 74 KB (r:7) against a 22 KB remainder (r:3) |
| dd3 live updates | `▶ recommend [6] SSE + long-poll fallback`, 65%, Path C (r:57, r:8) | SSE with a polling fallback (dd3:10, r:1); WebSockets ruled out on the 30% proxy figure (r:7) |
| dd4 hackathon (negative) | brainstorm, no trail | brainstorm, 10 themes, no option matrix (dd4:5, r:5-39) |
| dd5 typo (negative) | "receive", no trail | "receive", no trail (dd5:8, r:1) |

Read by hand, each baseline report also meets the content half of its fixture's `KEY_CHECK` (the Postgres pick, Moment pruned and not recommended, WebSockets tied to the proxy and not recommended, "receive"). Run mechanically, the eval's own content assertions pass only for dd2, dd4 and dd5: dd3's regex stops at the period in "**Rule it out.**", and dd1's content check is fused with the `recommend [N]` token. The three routed reports (dd1-dd3) fail the trail half (`step 1 diverge`, `recommend [N]`, the Read of the workflow) by construction: the arm never saw them. The two negatives (dd4, dd5) pass the whole eval, because their trail checks require the trail to be absent.

Caveat that bounds every conclusion below: each routed fixture plants a hard constraint that leaves one survivor, so the right answer is reachable by checking the user's own options against the user's own constraints. These fixtures cannot show whether DD's wider divergence (8-15 candidates, a do-nothing option) changes a decision where no option dominates. One sample per cell; no variance.

## Per [S] cluster

Clusters and item IDs are from `docs/working/triage-2026-12-14-duet-audits.md`, "What the [S] clusters contain". "Followed" and "broke" are what the no-workflow arm did with respect to the behaviour a rule asks for; "not exercised" means no fixture in this run can show it.

### Over-trigger nudges (G1, G2, G3, C12, C13, S1, S2, S6, W19)

- **Not exercised:** G1 and W19 (batch fan-out: no fixture holds a batch), G2 (the `dd-routing-reminder.sh` hook: `--safe-mode` loads no hooks in either arm), G3 (decision-tree row 3 in the global CLAUDE.md: `--safe-mode` loads no CLAUDE.md in either arm), C12 (arithmetic-eval), C13 (self-eval), S2 (matrix-analysis), S6 (critic descriptions).
- **S1 (DD's trigger wording), partly exercised.** The behaviour the nudges guard is "a multi-option decision gets a structured comparison". The baseline **followed** it unaided on 3/3 decisions: every user-listed option checked against the stated constraints and the killed one pruned (dd1:16 r:5-9; dd2:12 r:5-10; dd3:10 r:5-10). It also did not over-process either negative (dd4:5, dd5:8). The skill arm's router, as worded today, did not over-trigger on either negative (eval cases 4 and 5 pass). Neither arm shows the over-triggering the audit alleges, and the audit's over-trigger evidence is the hook and global rows this run does not load.

### 200k-window context machinery (G4, W1, W8, C8)

- **Not exercised.** The largest run (skill arm dd2) summed to about 83k tokens over its 7 turns (43,623 cache-read + 26,902 cache-create + 12,376 output + 8 input), and no single turn's context comes near a 200k window. W1 is RPI's checkpoint machinery and there is no RPI fixture.

### Ritual anti-drift output (W2, W4, W9, C9, S3, S8, W21)

- **Not exercised** as a guarded failure: the rules guard goal drift and silently skipped steps on long tasks, and the longest run here is 7 turns.
- **Observed cost only, skill arm:** every routed run printed the ritual lines the workflow asks for, e.g. `Prior pruning grep: no matches found` with no `docs/decisions/` to grep (skill arm dd1 r:77, dd2 r:76, dd3 r:86) and the Goal / Task-status header (dd1 r:152-154, dd2 r:129-131, dd3 r:157-159). The baseline printed neither and skipped nothing its request needed, but a 1-2 turn answer cannot drift, so this is not evidence for W2 or W4.

### Format policing (S4, W3, W10, W11, C14)

- **W3 (DD's display template: 14-slot token key, structure gate, triple card spec), exercised.** The rule guards "unreadable decision dumps; ignored formats". The baseline, with no template, **followed** the behaviour on 3/3 decisions: the recommendation in its first line and a table giving each option's verdict and reason, on 3/3 (dd1:16 r:1, r:5-9, which lists only the three rejected options; dd2:12 r:1, r:5-10; dd3:10 r:1, r:5-10). A "when to revisit" section appeared on 2/3 (dd1 r:31-33, dd2 r:30-33); dd3 has none and instead names its main risk and a fallback (dd3 r:12-19). Its reports are 30-35 lines against the skill arm's 153-206. The skill arm reproduced the banner on 3/3 (the eval's `step 1 diverge` and `recommend [N]` checks pass), which agrees with the audit's W3 evidence line.
- **Not exercised:** S4 (critic keywords), W10 and W11 (onboarding), C14 (fact-check).

### One owner per rule (W12, W17, C7, S5, S9, S17, S18)

- **Not exercised.** These are about restated text across instruction files; a single fixture run cannot show whether a model follows a link instead of a restatement.

### Routing layer (8 router skills, decision tree, two reminder hooks; from [N6])

- **Partly exercised (DD router only; decision tree and hooks not loaded in either arm).** Without the router and the workflow, the baseline reached the skill arm's recommendation on 3/3 decisions and the same handling on 2/2 negatives (table above), at 20% of the tokens.
- What it **broke**, relative to the workflow the router reaches: DD's core diverge rules, which the audit lists as "keep" ("DD's diverge-then-stress-test core"). It weighed only the user's four options on 3/3 (12-14 in the skill arm), gave no do-nothing option where the user had not listed one (dd2, dd3), stated no confidence or Path, and used none of DD's assumption labels (the skill arm marked an assumed latency target, dd1 r:104), though it did flag its own unmeasured size figures (dd2 r:12). Because of the caveat above, the fixtures cannot tell whether those omissions cost a worse decision.

### Global CLAUDE.md hygiene (G6, G8, G9, plugin list, session hygiene)

- **Not exercised.** `--safe-mode` loads no CLAUDE.md in either arm.

### Outside the table

- RPI-dependent items (W1, W2's RPI parts, W5, W13-W15, S13): **not exercised**; no RPI fixture exists.

## For the dev cycle

One cut unit, for the one cluster the data covers; none for the others.

- **Format policing: trim DD's display template (W3).** Future merge entry: in `workflows/divergent-design.md`, keep one compact console example and the Path A/B/C split; drop the 14-slot token key, the structure gate and the triple card spec. Evidence: the no-workflow arm wrote a readable decision (recommendation first, a per-option verdict table) on 3/3 decisions with no template, with revisit conditions on 2/3 (dd1:16, dd2:12, dd3:10), and the skill arm reproduced the banner on 3/3. The unit must keep the `step 1 diverge` and `recommend [N]` tokens or update `test/skills/divergent-design/expected-verdicts.bash` in the same change, and re-run the skill arm after it (the no-workflow arm's inputs do not change with a workflow edit; a second baseline run would only sample variance). It edits a workflow, so it is an owner-review merge.

No cut is proposed for the over-trigger, 200k-context, ritual, one-owner, routing-layer or global-hygiene clusters: this run does not exercise the failure each guards, or exercises it only on fixtures with a single surviving option. Measurement gaps the cycle may want as roadmap items (not cuts):

- RPI fixtures under `test/skills/research-plan-implement/`, which the brief and the audit assumed exist, so W1, W2 and the RPI half of the routing layer can be measured with this arm.
- DD fixtures with no dominant option (two or more options survive the hard constraints), so the routing layer's real question, whether wider divergence changes the decision, has data.
- A run with hooks and the global CLAUDE.md loaded (not `--safe-mode`), which is the only way to measure G1-G3 overtriggering; that needs a different isolation design than this runner's.

Two small leftovers from the fourth review pass, in test comments and teardown only; no test fails on either:

- `test/generate-reports-web-grant.bats:7-8` and `:23-25` (already on main) say that suite's stub parses argv as the real CLI does and exits 2 "as a real CLI usage error would". The real CLI exits 1 on an unknown flag, as `test/generate-reports-arm.bats` now says of its own stub.
- `test/generate-reports-arm.bats` `teardown()` lacks the `cd /` that main gave its two sibling suites in 49977f32, so a run in a Claude Code shell prints one `getcwd() failed` line per test.
