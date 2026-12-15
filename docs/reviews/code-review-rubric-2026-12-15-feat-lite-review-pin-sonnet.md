Commit: 203369eb
Fact-check runs: 1

# Code Review Rubric

**Scope:** `feat/lite-review-pin-sonnet`, full branch `main...HEAD` (pass 1, `--loop-pass`, at 203369eb: fact-check k=1, then the security, performance and api-consistency critics; no short-circuit, since no fact-check Incorrect was behavioral; Stage 2.5 does not run on a loop pass; delivery mode: the shared block as one file every agent read first, see the note below) | **Reviewed:** 2026-12-15 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 of the loop. Its three amber rows are fixed in dad18359. The final confirming pass (no `--loop-pass`, three fact-check runs, full panel) has not run yet.

Reports (pass 1, all at 203369eb): `code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md`, `security-review-2026-12-15-lite-review-pin-sonnet-p1.md`, `performance-review-2026-12-15-lite-review-pin-sonnet-p1.md`, `api-consistency-review-2026-12-15-lite-review-pin-sonnet-p1.md`. The shared `code-fact-check-report.md` is left as on main, so this branch does not overwrite another loop's record.

Delivery mode: the skill has the shared context block pasted into each agent's prompt. Here it was written once to a scratch file (63 KB: the rules for agents, the PR's intent, the prior finding, the diff at 203369eb, the commit messages and the enclosing files) and every agent was told to read that whole file first. Each agent got the same bytes; the orchestrator did not re-emit them four times.

Not run: the fix-commit drift check (`scripts/lite-review.py --mode fix-drift`) after the fix batch. It is a live `claude` call and the brief forbids one on this branch. The fix batch is wording only (dad18359), and the final confirming pass fact-checks it.

Performance gate directive (from the performance review, referenced once): `PERF-GATE: PASS · blocking=0 (Critical 0, High 0, Medium 0) · low=1 · informational=4 · commit=203369eb`.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

None in pass 1.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `workflows/review-fix-loop.md:156-157` said "A call in that replay read 21k–55k input tokens": that is the range of the ten Sonnet 5.5 calls; the Haiku 4.5 calls read 15,691 to 41,947. A reader could take it as the cost of the check on any model. Convergence: fact-check + api-consistency (F1, Minor); no tier change, the fact-check verdict is not Incorrect | Docs | Mostly Accurate | Fact-check pass 1 (claim 36), api-consistency-reviewer (F1) | for-author | — | Fixed (dad18359) | The sentence now reads "A Sonnet 5.5 call in that replay" and "about 20 cents on average". |
| A2 | Research doc Rollback line named "the devcontainer linker" as a way to reinstall after a revert. `devcontainer-config/link-claude-home.sh` only re-points symlinks at the copy in the image; a reader following the line would leave the installed script unchanged. A step a reader acts on, so it keeps its tier though it is the loop's own record | Docs | Incorrect (medium confidence), comment/doc only | Fact-check pass 1 (claim 14); relayed, not re-verified, by api-consistency-reviewer (F5) | for-author | — | Fixed (dad18359) | The line now says to re-run `install.sh` and, for the devcontainer target, rebuild the image. |
| A3 | Research doc said the replay's thirty calls used `--model claude-sonnet-5-5`; ten did (the other twenty ran the two Haiku ids). A count, so it keeps its tier | Docs | Incorrect (high confidence), comment/doc only | Fact-check pass 1 (claim 22) | for-author | — | Fixed (dad18359) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Research doc called the three direct stub calls "three more cases"; they sit in two test cases | Fact-check pass 1 (claim 4) | Mostly Accurate (loop's own record, loose wording) | for-author | — | Fixed (dad18359) |
| C2 | Commit ac72da8b's message says "its three direct cases"; same looseness as C1 | Fact-check pass 1 (claim 37) | Mostly Accurate (loop's own record, loose wording) | for-author | — | Won't-Fix (the message cannot change without a rebase, which this loop may not do; dad18359's message and the research doc carry the correct wording; this row is the record, since the override log is outside this brief) |
| C3 | Research doc said the installed script is "copied by both install routes"; the devcontainer target stages it for the image and the container links to that copy | Fact-check pass 1 (claim 13) | Mostly Accurate (loop's own record) | for-author | — | Fixed (dad18359) |
| C4 | Research doc called every `haiku` hit in the code-review skill "the critic-tier table"; one hit is the rule under the table | Fact-check pass 1 (claim 17) | Mostly Accurate (loop's own record) | for-author | — | Fixed (dad18359) |
| C5 | The research doc cites the bundled `claude-api` skill's model table for the id; the fact-check could not find that table on disk | Fact-check pass 1 (claim 7b) | Unverifiable | for-orchestrator-synthesis | — | Acknowledged (the table is part of the bundled skill, which the loop loaded in its session: cached 2026-11-03, row "Claude Sonnet 5.5, `claude-sonnet-5-5`"; the id also stands on claim 7a, executed, from the replay's run files) |
| C6 | `workflows/review-fix-loop.md:153-156` "report 7 of the 25 faults" did not say that 3 of the 7 were reported only in part (the replay doc counts a partial in recall) | Fact-check pass 1 (claim 35, Verified, scope caveat) | Verified with caveat | for-orchestrator-synthesis | — | Fixed (dad18359) |
| C7 | In this repo the drift check runs `scripts/lite-review.py` from the branch's own checkout (`workflows/review-fix-loop.md:129-130`), so a branch that edits the script runs its own edit as its check; constraint H1's exception list names the health check only. Older than this branch; the check is advisory and the full review passes run from the installed skill | security-reviewer (finding 1) | Informational | for-orchestrator-synthesis | — | Deferred (research doc, "For the dev cycle": whether H1's exception list should name this check is the owner's call) |
| C8 | `DEFAULT_MODEL` (`scripts/lite-review.py:100`) is now an undated id, so what serves the check can change with no commit, and nothing records which model answered: `findings.json` keeps the requested id and the loop's call passes no `--out`. Convergence: security + api-consistency; no tier change (no executed evidence or Incorrect verdict) | security-reviewer (finding 2), api-consistency-reviewer (F3) | Informational | for-orchestrator-synthesis | `fix/six-still-true-rows` 2026-11-20 Won't-Fix (override departed from — see chat) | Deferred (research doc, Gotchas and "For the dev cycle"; revisit if a dated Sonnet 5.5 id appears) |
| C9 | Nearly every prompt token of a call is billed as a one-hour cache write that is never read (`cacheReadInputTokens` 0 in all thirty replay envelopes); under Sonnet 5.5 input is 67 to 79% of a call's cost, so about a third of each call pays for an unread cache entry. The CLI did this under Haiku 4.5 too; the reviewer does not know whether the headless CLI can skip it | performance-reviewer (finding 1) | Low | for-author | — | Deferred (research doc, "For the dev cycle": one host call with and one without, on the live check already owed) |
| C10 | Cost grows with diff size: the largest measured call cost $0.30 for a 95 KB diff, and the reviewer's estimate at the 192 KB cap is about 47 cents, against the workflow's "about 20 cents" | performance-reviewer (finding 2) | Informational | for-author | — | Won't-Fix (the workflow now says the 20 cents is an average, dad18359; an extrapolated ceiling stays out of shipped text and is in the research doc, marked as an estimate) |
| C11 | The header's "~7.5k tokens" overhead figure (2026-08, Haiku 4.5, labelled so) may be low now: the reviewer's fit suggests about 15k fixed tokens per Sonnet 5.5 call (low confidence) | performance-reviewer (finding 3) | Informational | for-orchestrator-synthesis | — | Deferred (research doc, "For the dev cycle": measure with an empty range on the same host run) |
| C12 | `full` mode takes the new default with no measurement behind it, and other repos get it at their next install. Convergence: performance + api-consistency; both note it is disclosed | performance-reviewer (finding 4), api-consistency-reviewer (F5) | Informational | for-orchestrator-synthesis | — | Acknowledged (stated in the script header, lines 51-53, and in the research doc) |
| C13 | `--model` is the only flag whose `--help` line prints its default (`scripts/lite-review.py:266-273`) | api-consistency-reviewer (F2) | Informational | for-author | — | Won't-Fix (the default is printed so the header can point at `--help` and not repeat the id; the other flags' help is outside this unit) |
| C14 | Decision-log row 37 still says "Haiku default" (`docs/decisions/log.md:61`) | api-consistency-reviewer (F4) | Informational | for-orchestrator-synthesis | — | Deferred (research doc, "For the dev cycle"; `docs/decisions/` is the owner's) |
| C15 | Older than this branch and untouched by it: `scripts/lite-review.py:276` passes `--range`'s value to `git diff` with no `--end-of-options`, so a value starting with `-` reaches git as an option. Operator-shaped input | security-reviewer (primitive sweep, noted inline) | Informational | for-orchestrator-synthesis | — | Deferred (research doc, "For the dev cycle") |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/six-still-true-rows` / 2026-11-20 | `scripts/lite-review.py:68` `DEFAULT_MODEL` pins a dated Haiku id where the sibling script uses an alias; `--model` passed unvalidated | 🟡 Must-Address (Minor) → Won't-Fix | "A convention split, not a break: the alias resolves..., the dated pin keeps the loop's fix-drift results reproducible, `--model` reaches argv as its own element, and a bad id fails loud through the envelope check" | Departed from on one point, inherited on the rest. The branch drops the dated pin by the owner's choice of model (Q-470, the replay's merge question, answered [1]); no dated id for Sonnet 5.5 is known, so the reproducibility reason no longer holds and its loss is recorded as C8 (🟢, deferred), not re-raised as amber. The unvalidated `--model` part is inherited: argv element, fails loud. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The new id is the one the replay's Sonnet runs used | ✅ Confirmed | `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/findings.json:3` — `"model": "claude-sonnet-5-5",`; FC claim 7a (executed) | Fact-check pass 1 | for-orchestrator-synthesis |
| No test or script still names the old id | ✅ Confirmed | `rg -n 'claude-haiku-4-5' test scripts` → 0 matches; FC claim 16 (executed) | Fact-check pass 1 | for-orchestrator-synthesis |
| `--help` prints the model default from the constant | ✅ Confirmed | `scripts/lite-review.py:268` — `help="model id for the call (default: %(default)s)")`; FC claim 28 (executed: `--help` printed `(default: claude-sonnet-5-5)`) | Fact-check pass 1 | for-orchestrator-synthesis |
| The pin is real: the suite fails with the old id and passes with the new one | ✅ Confirmed | FC claim 18 (executed: 7 of 10 cases fail at ac72da8b, 10 of 10 pass at e48e454c) and claim 19 (executed: 132 of 132 on the nine suites) | Fact-check pass 1 | for-orchestrator-synthesis |

Not confirmed here (a critic's own endorsement, routed to the fact-check; the final pass's Stage 2.5 takes it): the headless call's argv is unchanged apart from the `--model` value (security-reviewer, endorsement 1).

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
| 1 | `workflows/review-fix-loop.md:153-157` | FC-35, FC-36, api F1, perf 2 | not composed: four notes on the precision of one sentence (whose range, whose average, partial matches, cost at the cap); no larger defect; A1, C6 and C10 cover them |
| 2 | `scripts/lite-review.py:100` | security 2, api F3, the 2026-11-20 override row | not composed: one residual, the undated id; C8 |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
