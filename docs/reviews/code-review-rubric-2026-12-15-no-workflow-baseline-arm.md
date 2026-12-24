Commit: 9bcb7e1f
Fact-check runs: 1, 1, 3, 3
# Code Review Rubric

**Scope:** feat/no-workflow-baseline-arm; pass 1 full branch 9c29f339...f9aeebed and pass 2 f9aeebed..f732ad6c (`--loop-pass`), pass 3 full branch 9c29f339...3147a00a, k=3; pass 4 (this one, k=3) 3147a00a..19b702d5 as it stands at 9bcb7e1f, limited to those changed lines by the owner (Q-479) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — exit condition 1 (clean convergence): no 🔴; every 🟡 fixed or acknowledged with a note; pass 4 found nothing to fix in the changed test lines. single-sample review; absence of findings is not an attestation

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The W3 evidence says the baseline wrote revisit conditions on 3/3 decisions; dd3's baseline report has none (2/3), and dd1's table lists only the rejected options (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:114`, `:138`). This is the evidence for the one proposed cut. | Docs (evidence) | Incorrect (high) | Fact-check claims 18a, 20 | for-author | — | ✅ Fixed a4d677a8 | — |
| A2 | Test 6 is named "...naming the value" but asserts only the message prefix; a mutation dropping the value passed (`test/generate-reports-arm.bats:178-188`). | Tests | Incorrect (high) | Fact-check claim 24b; api-consistency #5 | for-author | — | ✅ Fixed a4d677a8 | — |
| A3 | "--safe-mode still dropping user skills, plugins and memory" omits that built-in plugins and bundled skills still load (none invocable: no Skill tool) (`test/skills/generate-reports.bash:98-100`). | Docs (comment) | Mostly Accurate | Fact-check claim 26 | for-author | — | ✅ Fixed a4d677a8 | — |
| A4 | "No skill or workflow text reaches the model" holds for divergent-design only; other runners' `fixture_prompt` carries skill text (`test/skills/generate-reports.bash:100-101`). Performance #2 adds the quota cost of a contaminated baseline; api-consistency #4 the naming angle. | Docs (comment) | Mostly Accurate | Fact-check claim 27 + performance #2 + api-consistency #4 | for-author | — | ✅ Fixed a4d677a8 | — |
| A5 | The stub header says it knows "every flag the generator may pass"; it lacks `--allowedTools`, `--disallowedTools`, `--permission-mode`, `--permission-prompts` (fails closed on them) (`test/generate-reports-arm.bats:9-10,25-30`). | Tests (comment) | Mostly Accurate | Fact-check claim 22 | for-author | — | ✅ Fixed a4d677a8 | — |
| A6 | Research doc's "Found in review" bullet said `skill_has_reports` ignoring `.failed` makes an all-failed regeneration read as NOT RUN; a failed `claude` run still writes `<fixture>.report.md` (`generate-reports.bash:332-348`), so the eval fails the fixture instead (`research doc:145`) (pass 3). | Docs (claim about code) | Incorrect (high) | Fact-check claim 23 (r1, r2, r3), escalation E1 | for-author | — | ✅ Fixed 19b702d5 | — |
| A7 | Commit 3147a00a's body repeats A6's premise ("the pre-existing skill_has_reports/.failed gap is deferred") (pass 3). | Docs (commit message) | Incorrect (high) | Fact-check claim 33b (r2, r3) | for-author | — | Acknowledged | The commit is unmerged but this loop may not rewrite history; 19b702d5's body states the correction next to it in `git log`, A6 removed the doc bullet and C12 is closed, so no reader acts on the claim. Revisit trigger: anyone citing 3147a00a as the source of a `.failed` gap (e.g. a dev-cycle roadmap item) gets pointed at 19b702d5's body. |
| A8 | "it can only be made true by a baseline-only skill" predates a4d677a8; `skill_has_reports` now skips baseline reports (`research doc:43`) (pass 3). | Docs (claim about code) | Stale | Fact-check claim 7b (r1, r2, r3) | for-author | — | ✅ Fixed 19b702d5 | — |
| A9 | The `Failure-pattern grep:` evidence line attributed FP-097 to the first grep and omitted its FP-180 hit (`research doc:49-52`) (pass 3). | Docs (gate line) | Mostly Accurate | Fact-check claim 8 (r1, r2, r3) | for-author | — | ✅ Fixed 19b702d5 (value line unchanged; the grep line now names each grep's hits) | — |
| A10 | Stub comment said it exits 2 "as a real CLI usage error would"; CLI 2.1.347 exits 1 and accepts `--bare` and a positional prompt, so the stub is stricter (`test/generate-reports-arm.bats:25-30`) (pass 3). | Tests (comment) | Mostly Accurate | Fact-check claim 25 (r3) | for-author | — | ✅ Fixed 19b702d5 | — |
| A11 | The two older generator suites unset `CLAUDE_MODEL CLAUDE_FLAGS` but not `REPORT_ARM`; exported, it fails 29 of their 54 tests (`test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`) (pass 3). | Tests | Inconsistent | api-consistency pass 3 #1 | for-author | — | ✅ Fixed 19b702d5 (re-run with `REPORT_ARM=no-workflow` exported: 62/62 ok) | — |
| A12 | "It fails the trail half ... by construction" was said of every baseline report; the two negatives' trail checks require the trail to be absent, so dd4 and dd5 pass the whole eval (`research doc:100`) (pass 4). | Docs (claim about code) | Mostly Accurate | Fact-check claim 8 (r3) | for-author | — | ✅ Fixed (pass-4 fix commit) | — |
| A13 | `check_report_stamp` was listed as a reader of `<fixture>.report.md`; it reads `<fixture>.stamp` (`research doc:43`, `test/skills/runner-contract.bash:259`) (pass 4). | Docs (claim about code) | Mostly Accurate | Fact-check claim 2 (r3) | for-author | — | ✅ Fixed (pass-4 fix commit) | — |
| A14 | dd4's baseline cost is 0.0354664 USD, 0.035 rounded, not 0.036; new in 19b702d5 (`research doc:86`) (pass 4). | Docs (figure) | Mostly Accurate | Fact-check claim 5 (r1, r2, r3) | for-author | — | ✅ Fixed (pass-4 fix commit) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `skill_has_reports` globs `output/*.report.md`, so baseline-only reports would switch on a skill's report suites, contradicting "no eval suite grades them" (`test/skills/runner-contract.bash:137-148`). | api-consistency #1 | Minor | for-author | — | Fixed a4d677a8 |
| C2 | The stamp's `arm <name>` line is outside `report_stamp`'s documented grammar (`test/skills/runner-contract.bash:198-211`, `generate-reports.bash:228`). | api-consistency #2 | Minor | for-author | — | Fixed a4d677a8 |
| C3 | The baseline stamp carries a `skill` hash the arm does not consume. | api-consistency #3 | Informational | for-author | — | Fixed a4d677a8 |
| C4 | The arm suffix is not reserved: a fixture named `X.no-workflow` collides with fixture `X`'s baseline files (`generate-reports.bash:208-226`). | security #1 | Informational | for-author | — | Fixed a4d677a8 |
| C5 | The cut unit says to re-run both arms, but the baseline's inputs do not change with a workflow edit (`research doc:187`). | performance #1 | Informational | for-author | — | Fixed a4d677a8 |
| C6 | Research-doc wording: "not by exit code" (runs are judged by exit code and result event, :10); skill-arm stamps did change (harness line, :17); outcome table cites (dd1 r:5-9 has 3 rows and the cron is pruned on delay; dd2's 22 KB is r:3, :84); "labelled no assumption" vs dd2 r:12's caveat (:124). | Fact-check claims 1, 4, 13, 19 | Mostly Accurate (loop records) | for-author | — | Fixed a4d677a8 |
| C7 | Refusal quotes with `%q` while `FIXTURE_*` errors use `'...'`; matches the `CLAUDE_FLAGS` precedent. | api-consistency #5 | Informational | for-author | — | Won't-Fix (matches the CLAUDE_FLAGS `%q` precedent; no override-log row: green, no human decision) |
| C8 | Research doc :17 "as for any generator edit": the harness hash skips comment and blank lines, so only a code-line edit changes it (pass 2). | Fact-check pass 2, claim 2 | Mostly Accurate (loop records) | for-author | — | Fixed (pass-2 fix commit) |
| C9 | Refusal message says "infix" for what the code calls `ARM_SUFFIX` and the rule calls an ending (`generate-reports.bash:421-425`) (pass 2). | api-consistency pass 2 #1 | Minor | for-author | — | Fixed (pass-2 fix commit) |
| C10 | The stamp-format bump rule read as universal next to the arm-line exception (`runner-contract.bash:201-216`) (pass 2). | api-consistency pass 2 #2 | Informational | for-author | — | Fixed (pass-2 fix commit) |
| C11 | The new `skill_has_reports` negative case sits in `generate-reports-arm.bats`, apart from its siblings in `eval-helpers-gating.bats` (pass 2). | api-consistency pass 2 #3 | Informational | for-author | — | Won't-Fix (the function-level test covers all three consumers; the arm suite is where the arm's contract lives; green, no human decision, so no override-log row) |
| C12 | `skill_has_reports` ignores `.failed` markers, so an all-failed skill-arm regeneration reads as NOT RUN, not a failure; pre-existing on main, unmasked here (`runner-contract.bash:144-151`) (pass 2). | security pass 2 #1 | Informational | for-author | — | Won't-Fix (premise refuted by pass-3 fact-check claim 23: a failed run still writes its report file, so the gate stays true and the eval fails loudly; the research-doc bullet was removed in 19b702d5) |
| C13 | "the two negatives cost the same in both": about the same (dd4 0.033 vs 0.035 USD, recorded here as 0.036 until A14, dd5 0.021 vs 0.018) (`research doc:76`) (pass 3). | Fact-check claim 13 | Mostly Accurate (loop records) | for-author | — | Fixed 19b702d5 |
| C14 | Baseline reports meet the KEY_CHECK content half only by hand reading; the eval's own content assertions pass for dd2, dd4, dd5 only (dd3 regex stops at a period; dd1 fused with `recommend [N]`) (`research doc:90`) (pass 3). | Fact-check claim 16 (r3) | Mostly Accurate (loop records) | for-author | — | Fixed 19b702d5 |
| C15 | "'Arm' exists only in runs/review-arms/" is too broad: two cross-model scripts use arms (`research doc:11`) (pass 3). | Fact-check claim 34 (r1) | Mostly Accurate (loop records) | for-author | — | Fixed 19b702d5 |
| C16 | Commit 0f0912f1's "no skill or workflow text reaches the model" lacks the runner-prompt qualifier the code comment gained in a4d677a8 (pass 3). | Fact-check claim 31 (r1) | Mostly Accurate (loop records) | for-author | — | Won't-Fix (history; the code comment carries the qualifier) |
| C17 | Commit 3147a00a's "the research doc says only a generator code-line edit moves the harness hash": the doc does not say "only", and transcript.jq and runner-settings code edits move it too (pass 3). | Fact-check claim 33a (r2) | Mostly Accurate (loop records) | for-author | — | Won't-Fix (history; the doc's wording is accurate) |
| C18 | The no-workflow "not a report" case lives apart from its siblings in `eval-helpers-gating.bats` (`test/generate-reports-arm.bats:209-218`) (pass 3, carried from C11). | api-consistency pass 3 #2 | Informational | for-author | — | Won't-Fix (same as C11) |
| C19 | Commit 19b702d5's "these fix its amber and green rows" is too broad: A7 was acknowledged and C16-C18 were won't-fix (pass 4). | Fact-check claim 16 (r3) | Mostly Accurate (loop records) | for-author | — | Won't-Fix (history; this rubric holds the true statuses; no human decision, so no override-log row) |
| C20 | The web-grant suite's stub comment still says it exits 2 "as a real CLI usage error would", which the arm suite's corrected comment contradicts; unchanged lines, already on main (`test/generate-reports-web-grant.bats:7-8`, `:23-25`) (pass 4). | api-consistency pass 4 #1 + fact-check escalation (r1, r2, r3) | Informational | for-orchestrator-synthesis | — | 🟢 Open (outside the lines the owner asked to review; listed in the research doc's "For the dev cycle") |
| C21 | The arm suite's `teardown()` lacks the `cd /` main gave its siblings in 49977f32, so a run in a Claude Code shell prints 8 `getcwd() failed` lines; all tests pass (`test/generate-reports-arm.bats:97-99`) (pass 4). | Fact-check escalation (r3) | Informational | for-author | — | 🟢 Open (a code edit here would again be unreviewed; listed in the research doc's "For the dev cycle") |

---

## ↩️ Considered Overrides

Scan: pre-filter, 40 of 1124 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `skill-fixtures` / 2026-09-24 | CLAUDE_FLAGS/CLAUDE_MODEL word-split into claude argv (`generate-reports.bash`) | 🟢 → Won't-Fix (intended) | operator-controlled | Inherited; security traced CLAUDE_FLAGS adding a system prompt in the baseline arm and did not re-raise it. |
| `skill-fixtures` / 2026-09-24 | Runners sourced into the generator's global scope (C6) | 🟡 → accepted | settled | Inherited; a runner re-setting REPORT_ARM after validation fails closed at the stamp check. |
| `skill-fixtures` / 2026-09-24 | `trap ... RETURN` skipped under set -e | 🟢 → Won't-Fix | settled | Inherited; not re-raised. |
| `skill-fixtures` / 2026-09-24 | `--tools` variadic swallowing a CLAUDE_FLAGS word | 🟢 → Won't-Fix (intended) | settled | Inherited; not re-raised. |
| `skill-fixtures` / 2026-09-24 | `RUNNER_ALLOWED_TOOLS` naming mismatch | 🟢 → Won't-Fix | settled | Inherited; not re-raised. |

Pass 4 ran main's copy of `scripts/override-log-prefilter.py`, because the installed skills do not carry it yet. Four of its 40 rows concern `generate-reports.bash` or `runner-contract.bash` (log lines 128, 131, 136 and 137, all `skill-fixtures`); no critic re-raised any. Passes 1-3 used a targeted grep for the changed files' paths and identifiers.

---

## ✅ Confirmed Good

| # | Claim | Evidence | Backing |
|---|---|---|---|
| G1 | For the divergent-design runner (tree mode, `CLAUDE_FLAGS` unset) the no-workflow arm's argv differs from the skill arm's only by the `--system-prompt-file <SKILL.md>` pair, stdin is identical, and no `fixture_base` file reaches its temp dir. | `test/skills/generate-reports.bash:270-274`: `if [ "$REPORT_ARM" = skill ]; then claude_args+=(--system-prompt-file "$SKILL_FILE")` | Submitted claim 35 (security), Verified, executed; Scope covers one call per arm for dd1 plus the demo-runner bats parity tests, not `CLAUDE_FLAGS` set or web-grant/deny-record runners |
| G2 | Every committed no-workflow call ran with tools `["Glob","Grep","Read"]`, no MCP servers, no extra directories and no permission denials. | the five `*.no-workflow.transcript.jsonl` init and result events | Submitted claim 36 (security), Verified, executed; Scope: what the CLI wrote to the stream |
| G3 | `skill_has_reports` is false with only no-workflow reports (with or without `.failed`/stamp files) and true once a skill-arm report exists. | `test/skills/runner-contract.bash:147`: `[[ "$f" == *.no-workflow.report.md ]] && continue` | Submitted claim 37 (security), Verified, executed |
| G4 | The baseline cost 46,463 tokens / 0.22 USD for 5 calls against the skill arm's 231,304 / 1.47 USD (15% of the USD, 20% of the tokens). | result events of the ten committed transcripts | Submitted claim 38 (performance), Verified, executed; one sample per cell |
| G5 | The three generator suites pass (62/62) with `REPORT_ARM` unset, exported as `no-workflow` or exported as `bogus`, beside the teardown lines main added; with `no-workflow` exported, 29 of the two older suites' 54 tests failed at 3147a00a. | `test/generate-reports.bats:18`: `unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM` | Claims 13 and 17 (pass 4), Verified, executed |
| G6 | The arm suite's stub exits 2 on an unknown flag, a missing value, a repeated `--system-prompt-file`, `--bare` and a stray positional argument. | `test/generate-reports-arm.bats:60`: `-*) echo "error: unknown option '$1'" >&2; exit 2 ;;` | Claim 9 (pass 4), Verified, executed; Scope excludes a repeat of another flag and a flag taken as another flag's value |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `test/skills/generate-reports.bash:97-107` | FC-26, FC-27, perf-2, api-4 | distinct defects: each states its own mechanism and fix (comment accuracy, quota, naming); A4 already joins three of them |
| 2 | `test/skills/generate-reports.bash:208-228` | sec-1, api-2, api-3 | distinct defects: path collision vs stamp grammar vs stamp content |

Pass 3: No multi-source co-located clusters qualified (the pass-3 🟡 rows each have one source; api #1 sits in the two older suites, which no other report cites).

Pass 4: No multi-source co-located clusters qualified (its three 🟡 rows each have the fact-check as their only source).

---

## Cap decision after the send-back (dispatch 2): `escalate`

The gate refused f594e368 for a conflict with the default branch, and the loop was sent back. ddddc68f merges the default branch in. This loop had used its 3 iterations, and the send-back exemption check in `workflows/review-fix-loop.md` ("A send-back with an unchanged code diff needs no cap decision") exits 1 at ddddc68f: this rubric has no `Loop closed at` line, because pass 3 was not itself clean and no pass reviewed its fixes. So the merge and its test run stand as an uncounted pass, no fourth pass was run, and the cap decision is **escalate** (the unit has no separable part to split off, and nothing argues for abandoning it). The branch ends with a `handoff: blocked` marker carrying the question below.

### Iterations (3 completed)

Passes 1 and 2 were loop passes with one fact-check run each; pass 3 was the final confirming pass, full branch at 3147a00a, with three. The send-back pass is not counted.

### Remaining Must Fix

None.

### Remaining Must Address

None open: A1-A6 and A8-A11 are fixed, and A7 is acknowledged with a revisit trigger. Not confirmed by any pass: 19b702d5, which fixed pass 3's rows (7 lines added and 6 removed in `test/generate-reports-arm.bats`, `test/generate-reports.bats` and `test/generate-reports-web-grant.bats`, and research-doc wording). No fix-drift check of that commit is on record.

### Convergence diagnosis (one sentence)

The loop converged on exit condition 1, but its confirming pass found amber rows, so the fixes to them are unreviewed and the loop was never marked closed, which is the one thing the send-back exemption needs.

### Recommended action (ship-with-issues / split-PR / pause for redesign)

Ship as is, at the owner's call. Outside `docs/` the merge changed nothing: `git diff 9c29f339 f594e368` and `git diff main ddddc68f`, both limited to paths outside `docs/`, have the same `git patch-id`. After the merge the three generator suites pass 62/62, all 38 suites that source the changed harness files pass 466/466, `divergent-design-eval.bats` passes 5/5 and `scripts/hermeticity-lint --root .` passes. The alternative is a fourth pass (iteration 4 of 4), which only the owner can authorize.

### The owner's answer, and pass 4 (dispatch 3)

The owner answered Q-479, the question of whether to merge as is or run one more pass: "None of the above. Resolve any merge conflicts then do a review of just the changed lines." (`docs/human-author/answers-12-23-26.txt`, line 8.) That authorizes the pass past the cap and sets its scope.

- Main was merged in again (9bcb7e1f) with no conflict.
- "The changed lines" was read as commit 19b702d5, the one the question named as unreviewed. Since 3147a00a no other commit of this loop's own changed a line outside `docs/`.
- Pass 4 was a full code-review run on that range: three fact-check runs, all three core critics, and the submitted-claims check.
- It found nothing to fix in the changed test lines. Its three amber rows (A12-A14) are wording and one rounded figure in the research doc. Their fix touches `docs/` only, so every line this branch changes outside `docs/` has been through a review pass.
- This file has no `Loop closed at` line, because the pass found amber rows and so was not itself clean.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
