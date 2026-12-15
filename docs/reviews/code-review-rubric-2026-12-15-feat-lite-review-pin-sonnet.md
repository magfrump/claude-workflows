Commit: 30cb8387
Loop closed at 30cb8387
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `feat/lite-review-pin-sonnet`, full branch `main...HEAD` (pass 1, `--loop-pass`, at 203369eb: fact-check k=1, then the security, performance and api-consistency critics; no short-circuit, since no fact-check Incorrect was behavioral. Final confirming pass, no `--loop-pass`, at 30cb8387: fact-check k=3, the same three critics, and Stage 2.5 on the critics' seven routed endorsement claims. Delivery mode in both passes: the shared block as one file every agent read first, see the note below) | **Reviewed:** 2026-12-15 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Two passes, iterations 1 and 2 of the loop's 3. Pass 1's three amber rows are fixed in dad18359. The final confirming pass found no red and no amber: the merged fact-check has 57 claims (49 Verified, 7 Mostly accurate, 1 Unverifiable, none Incorrect or Stale; the three runs agreed on 51 of 57), and the critics' ten findings (one Low, nine Informational) all repeat rows pass 1 already filed. Its eight new rows are C16 to C23, all green. Five of them (C16 to C20) are loose wording in the loop's own records (this rubric and the research doc), fixed in the commit after 30cb8387; that commit touches no shipped file.

Reports, pass 1 (all at 203369eb): `code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md`, `security-review-2026-12-15-lite-review-pin-sonnet-p1.md`, `performance-review-2026-12-15-lite-review-pin-sonnet-p1.md`, `api-consistency-review-2026-12-15-lite-review-pin-sonnet-p1.md`. Final pass (all at 30cb8387): the merged fact-check `code-fact-check-report-2026-12-15-lite-review-pin-sonnet-final.md` with its three runs `code-fact-check-report-r1-`, `-r2-` and `-r3-2026-12-15-lite-review-pin-sonnet-final.md`; Stage 2.5 `code-fact-check-submitted-claims-2026-12-15-lite-review-pin-sonnet.md` (its verdicts are also appended to the merged report as claims 58 to 64); critics `security-review-`, `performance-review-` and `api-consistency-review-2026-12-15-lite-review-pin-sonnet-final.md`. The shared `code-fact-check-report.md` is left as on main, so this branch does not overwrite another loop's record.

Delivery mode: the skill has the shared context block pasted into each agent's prompt. Here it was written once to a scratch file (63 KB in pass 1, 85 KB in the final pass: the rules for agents, the PR's intent, the prior finding, the diff, the commit messages and the enclosing files) and every agent was told to read that whole file first. Each agent of a pass got the same bytes; the orchestrator did not re-emit them for each agent. In the final pass the diff in that file left out the four pass-1 reports, which the file labels context only.

Not run: the fix-commit drift check (`scripts/lite-review.py --mode fix-drift`) after either fix batch. It is a live `claude` call and the brief forbids one on this branch. Both fix batches are wording only (dad18359, which the final pass fact-checked, and the commit after 30cb8387, which changes this rubric and the research doc).

Performance gate directive (from the final performance review, referenced once): `PERF-GATE: PASS · blocking=0 (Critical 0, High 0, Medium 0) · low=1 · informational=3 · commit=30cb8387`.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

None in either pass.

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
| C2 | Commit ac72da8b's message says "its three direct cases"; same looseness as C1 | Fact-check pass 1 (claim 37); fact-check final (claim 49; r1, r2, r3) | Mostly Accurate (loop's own record, loose wording) | for-author | — | Won't-Fix (the message cannot change without a rebase, which this loop may not do; dad18359's message and the research doc carry the correct wording; this row is the record, since the override log is outside this brief) |
| C3 | Research doc said the installed script is "copied by both install routes"; the devcontainer target stages it for the image and the container links to that copy | Fact-check pass 1 (claim 13) | Mostly Accurate (loop's own record) | for-author | — | Fixed (dad18359) |
| C4 | Research doc called every `haiku` hit in the code-review skill "the critic-tier table"; one hit is the rule under the table | Fact-check pass 1 (claim 17) | Mostly Accurate (loop's own record) | for-author | — | Fixed (dad18359) |
| C5 | The research doc cites the bundled `claude-api` skill's model table for the id; the fact-check could not find that table on disk | Fact-check pass 1 (claim 7b); fact-check final (claim 19: r1 Unverifiable, r2 and r3 Verified) | Unverifiable | for-orchestrator-synthesis | — | Acknowledged (in the final pass two of the three runs found the table on disk in the bundled skill and verified the id, the no-date-suffix rule and the $2 and $10 list prices; the third did not find it, and the most severe verdict stands in the merged report; the id also stands on the replay's run files, executed) |
| C6 | `workflows/review-fix-loop.md:153-156` "report 7 of the 25 faults" did not say that 3 of the 7 were reported only in part (the replay doc counts a partial in recall) | Fact-check pass 1 (claim 35, Verified, scope caveat) | Verified with caveat | for-orchestrator-synthesis | — | Fixed (dad18359) |
| C7 | In this repo the drift check runs `scripts/lite-review.py` from the branch's own checkout (`workflows/review-fix-loop.md:129-130`), so a branch that edits the script runs its own edit as its check; constraint H1's one interim exception names the health check and a self-merged `install.sh`, and not this check. Older than this branch; the check is advisory and the full review passes run from the installed skill. The final security review reached it again (finding 2), with no new evidence | security-reviewer (pass 1 finding 1; final finding 2) | Informational | for-orchestrator-synthesis | — | Deferred (research doc, "For the dev cycle": whether H1's exception list should name this check is the owner's call) |
| C8 | `DEFAULT_MODEL` (`scripts/lite-review.py:100`) is now an undated id, so what serves the check can change with no commit, and nothing records which model answered: `findings.json` keeps the requested id and the loop's call passes no `--out`. Convergence: security + api-consistency; no tier change (no executed evidence or Incorrect verdict) | security-reviewer (pass 1 finding 2; final finding 1), api-consistency-reviewer (pass 1 F3; final F1 and F2) | Informational | for-orchestrator-synthesis | `fix/six-still-true-rows` 2026-11-20 Won't-Fix (override departed from — see chat) | Deferred (research doc, Gotchas and "For the dev cycle"; revisit if a dated Sonnet 5.5 id appears) |
| C9 | Nearly every prompt token of a call is billed as a one-hour cache write that is never read (`cacheReadInputTokens` 0 in all thirty replay envelopes); under Sonnet 5.5 input is 67 to 79% of a call's cost, so about a third of each call pays for an unread cache entry. The CLI did this under Haiku 4.5 too; the reviewer does not know whether the headless CLI can skip it. The final review reproduced each Sonnet 5.5 envelope's cost as cache-write tokens at $4 per million plus output at $10 per million, so the share is 34 to 39% of a call | performance-reviewer (pass 1 finding 1; final finding 1) | Low | for-author | — | Deferred (research doc, "For the dev cycle": one host call with and one without, on the live check already owed) |
| C10 | Cost grows with diff size: the largest measured call cost $0.30 for a 95 KB diff, and the reviewer's estimate at the 192 KB cap is about 47 cents, against the workflow's "about 20 cents". The final review's second method and the fact-check's put the cap estimate between 45 and 53 cents | performance-reviewer (pass 1 finding 2; final finding 2) | Informational | for-author | — | Won't-Fix (the workflow now says the 20 cents is an average, dad18359; an extrapolated ceiling stays out of shipped text and is in the research doc, as a range marked as estimates) |
| C11 | The header's "~7.5k tokens" overhead figure (2026-08, Haiku 4.5, labelled so) may be low now: the reviewer's fit suggests about 15k fixed tokens per Sonnet 5.5 call (low confidence), and the final review's same fit on the Haiku 4.5 envelopes about 10.6k | performance-reviewer (pass 1 finding 3; final finding 3) | Informational | for-orchestrator-synthesis | — | Deferred (research doc, "For the dev cycle": measure with an empty range on the same host run) |
| C12 | `full` mode takes the new default with no measurement behind it, and other repos get it at their next install. Convergence: performance + api-consistency; both note it is disclosed | performance-reviewer (pass 1 finding 4), api-consistency-reviewer (pass 1 F5; final F1) | Informational | for-orchestrator-synthesis | — | Acknowledged (stated in the script header, lines 51-53, and in the research doc) |
| C13 | `--model` is the only flag whose `--help` line prints its default (`scripts/lite-review.py:266-273`) | api-consistency-reviewer (F2) | Informational | for-author | — | Won't-Fix (the default is printed so the header can point at `--help` and not repeat the id; the other flags' help is outside this unit) |
| C14 | Decision-log row 37 still says "Haiku default" (`docs/decisions/log.md:61`) | api-consistency-reviewer (F4) | Informational | for-orchestrator-synthesis | — | Deferred (research doc, "For the dev cycle"; `docs/decisions/` is the owner's) |
| C15 | Older than this branch and untouched by it: `scripts/lite-review.py:276` passes `--range`'s value to `git diff` with no `--end-of-options`, so a value starting with `-` reaches git as an option. Operator-shaped input | security-reviewer (pass 1 primitive sweep; final finding 3) | Informational | for-orchestrator-synthesis | — | Deferred (research doc, "For the dev cycle") |
| C16 | This rubric's row C7 and the research doc's dev-cycle note said H1's exception names the health check only; the exception (`docs/constraints.md:3`) also names a self-merged `install.sh` reaching the host. The conclusion, that it does not name the drift check, holds | Fact-check final (claims 7 and 37; r1, r2) | Mostly Accurate (loop's own record) | for-author | — | Fixed (commit after 30cb8387) |
| C17 | This rubric's Considered Overrides row described the 2026-11-20 finding as "where the sibling script uses an alias"; the override-log row says decision-log row 48 suggests the bare alias `claude-sonnet-5` | Fact-check final (claim 12; r1, r2, r3) | Mostly Accurate (loop's own record) | for-author | — | Fixed (commit after 30cb8387) |
| C18 | Research doc's list of remaining `haiku` hits left out one line of the code-review skill's critic section, the "Measured on haiku 4.5" note above the table (`skills/code-review/SKILL.md:971`) | Fact-check final (claim 29; r2, r3) | Mostly Accurate (loop's own record) | for-author | — | Fixed (commit after 30cb8387) |
| C19 | Research doc's Review section said the green rows this branch does not act on are under "For the dev cycle"; rows C2 and C5 have no entry there | Fact-check final (claim 31; r2) | Mostly Accurate (loop's own record) | for-author | — | Fixed (commit after 30cb8387) |
| C20 | Research doc's note on `--range` said the repo's rule is to put a separator before operator-shaped text; the rule asks for `--` or `./` before path arguments, and for a revision range the separator is `--end-of-options` | Fact-check final (claim 40; r3) | Mostly Accurate (loop's own record) | for-author | — | Fixed (commit after 30cb8387) |
| C21 | Older than this branch and not in its diff: `workflows/review-fix-loop.md:170-171` says the script is installed "by both install routes (README and the devcontainer linker)"; the linker only links to the copy in the image. Loose, not wrong: the script does resolve at that path on both routes. Convergence: fact-check note + api-consistency; no tier change | Fact-check final (note to the orchestrator, r1), api-consistency-reviewer (final F3) | Informational | for-orchestrator-synthesis | — | Deferred (research doc, "For the dev cycle": a one-line wording follow-up; the brief gives this unit one sentence of the workflow) |
| C22 | Whether a call at the 192 KB diff cap stays under the 600 s timeout is not measured: the slowest of the ten Sonnet 5.5 calls took 56 s, and wall time followed output tokens in those calls. The performance review's endorsement of the headroom at the cap is pending execution verification | Fact-check Stage 2.5 (claim 61b), performance-reviewer (final endorsement 2) | Unverifiable | for-orchestrator-synthesis | — | Deferred (research doc, "For the dev cycle": one large range on the host run already owed) |
| C23 | Two notes on shipped prose that need no change now. The workflow's "1.4 times" is a list-price ratio and the call runs on the subscription, whose weighting of the two models is not measured (the sentence says "at list price"). The script header and the workflow name the model in words ("Sonnet 5.5"); `--help` and the test follow the constant, these two sentences do not | performance-reviewer (final finding 4), fact-check Stage 2.5 (claim 64, scope note) | Informational | for-orchestrator-synthesis | — | Acknowledged (both in the research doc, "For the dev cycle") |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/six-still-true-rows` / 2026-11-20 | `scripts/lite-review.py:68` `DEFAULT_MODEL` pins a dated Haiku id where decision-log row 48 suggests the bare alias `claude-sonnet-5`; `--model` passed unvalidated | 🟡 Must-Address (Minor) → Won't-Fix | "A convention split, not a break: the alias resolves..., the dated pin keeps the loop's fix-drift results reproducible, `--model` reaches argv as its own element, and a bad id fails loud through the envelope check" | Departed from on one point, inherited on the rest. The branch drops the dated pin by the owner's choice of model (Q-470, the replay's merge question, answered [1]); no dated id for Sonnet 5.5 is known, so the reproducibility reason no longer holds and its loss is recorded as C8 (🟢, deferred), not re-raised as amber. The unvalidated `--model` part is inherited: argv element, fails loud. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The new id is the one the replay's Sonnet runs used | ✅ Confirmed | `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/findings.json:3` — `"model": "claude-sonnet-5-5",`; FC pass 1 claim 7a and final claims 13 and 18 (executed) | Fact-check pass 1 and final (r1, r2, r3) | for-orchestrator-synthesis |
| No test or script still names the old id | ✅ Confirmed | `rg -n 'claude-haiku-4-5' test scripts` → 0 matches; FC pass 1 claim 16 and final claim 28 (executed) | Fact-check pass 1 and final | for-orchestrator-synthesis |
| `--help` prints the model default from the constant | ✅ Confirmed | `scripts/lite-review.py:268` — `help="model id for the call (default: %(default)s)")`; FC pass 1 claim 28 and Stage 2.5 claim 64 (executed: `--help` printed `(default: claude-sonnet-5-5)`, and followed the constant under two other values). Not covered: the model's name in the header and workflow prose (C23) | Fact-check pass 1; Stage 2.5 (api-consistency-reviewer's claim) | for-orchestrator-synthesis |
| The pin is real: the suite fails with the old id and passes with the new one | ✅ Confirmed | `test/lite-review-fix-drift-prompt.bats:24` — `expect=(-p --model claude-sonnet-5-5 --output-format json)`; FC pass 1 claims 18 and 19 and final claims 30 and 50 (executed: 7 of 10 cases fail at ac72da8b, 10 of 10 pass at e48e454c, 132 of 132 on the nine suites); Stage 2.5 claims 60 and 63 (executed: the same seven cases fail under two other default ids). Not covered: the three cases that call the stub directly or grep, which pass whatever the default is | Fact-check pass 1 and final; Stage 2.5 (security-reviewer's and api-consistency-reviewer's claims) | for-orchestrator-synthesis |
| Apart from the model value, the headless call is the same as on main: same argv, empty working directory, same prompt bytes | ✅ Confirmed | `scripts/lite-review.py:240` — `"--model", model,`; Stage 2.5 claim 58 (executed with a recording stub on copies of main and 30cb8387, both modes: the argv differs only in the id, no `--bare`, the directory has no entries). Not covered: what a live `claude` does with that argv | Stage 2.5 (security-reviewer's claim) | for-orchestrator-synthesis |
| The diff adds no subprocess call, file write, network call or dependency file, and leaves `FINDING_RE`, the prompts and the envelope check as they were | ✅ Confirmed | `scripts/lite-review.py:100` — `DEFAULT_MODEL = "claude-sonnet-5-5"` (with the `--model` help line and docstring prose, the script's only changed lines); Stage 2.5 claim 59 (executed: grep of every changed line, and both failure paths give the same output on main and 30cb8387) | Stage 2.5 (security-reviewer's claim) | for-orchestrator-synthesis |
| The script's contract is unchanged: same flags, same record fields, same output lines and exit codes; `--model` still overrides and reaches `claude` as one argv element | ✅ Confirmed | `scripts/lite-review.py:267` — `ap.add_argument("--model", default=DEFAULT_MODEL,`; Stage 2.5 claim 62 (executed against a stub on both trees). Not covered: the `--help` text, which changed on purpose, and the record's `model` value when `--model` is omitted | Stage 2.5 (api-consistency-reviewer's claim) | for-orchestrator-synthesis |
| The 600 s default timeout is unchanged and is 10.6 times the slowest of the ten measured Sonnet 5.5 calls | ✅ Confirmed | `scripts/lite-review.py:273` — `ap.add_argument("--timeout", type=int, default=600, help="seconds per call")`; Stage 2.5 claim 61a (executed: `duration_ms` of the ten envelopes, slowest 56,447 ms). Not covered: a call at the diff cap (C22) | Stage 2.5 (performance-reviewer's claim) | for-orchestrator-synthesis |

Pending execution verification, not confirmed: the performance review's endorsement that a call at the diff cap stays under the timeout (Stage 2.5 claim 61b, Unverifiable; row C22).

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

Final pass: no new cluster. Its critic findings fall in cluster 1 (performance 2 and 4), cluster 2 (security 1, api F1 and F2) or on single rows (C7, C9, C11, C15, C21), and none combines with another into a larger defect.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
