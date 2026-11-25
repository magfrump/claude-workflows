Commit: 67cbfe8c

# Code Review Rubric

**Scope:** test/hook-tests-that-cannot-fail, 7280404f...67cbfe8c (five files under `test/hooks/`: a git-environment helper, a suite of nested hostile runs, and fixes in three hook suites; one research doc; no hook is changed) | **Reviewed:** 2026-11-25 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

How the loop has run so far. One iteration, a loop pass; the full pass that closes the loop comes next and will update this file.

- **Iteration 1 of 3** (loop pass, full scope at 67cbfe8c; delivery: the diff alone, one shared copy read by every agent). One code-fact-check run (opus, k=1): 47 claims, 37 Verified, 9 Mostly accurate, 1 Unverifiable, none Incorrect. Security and performance critics (opus), in parallel: security 5 Informational; performance 1 Low, 1 Informational. Endorsement claims the critics routed for verification stay pending until the full pass (a loop pass does not run that stage). Fixes: db8ec47e, and one wording in the commit that adds this file.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand. Each must carry a resolution or a **qualifying author note**. A qualifying note
does not just explain the finding — it records where the deferred work will be found
again, so a yellow finding cannot get lost in the codebase: either (a) a **discoverable
TODO** — a `TODO` comment in code at the finding's site, or a tracked follow-up entry
(issue, `docs/working/questions.md` entry, or similar) the note links to — or (b) a
**concrete revisit trigger** — a named, observable condition under which the finding must
be reopened (e.g. "if this handler starts accepting user uploads", "if p99 > 200ms"). A
note with neither ("known, acceptable for now") is not qualifying; the row stays open for
[next-action derivation](chat-synthesis.md#next-action-derivation).

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The failing output quoted under the reproduction one-liner (cases 209 and 211) came from a run of every suite, not from the one-liner, which prints cases 1 and 2 (research doc `:42-50` at 67cbfe8c) | Docs | Mostly accurate | Iteration 1: fact-check claim 5 (executed) | for-author | — | ✅ Fixed in db8ec47e | The doc now says which run the output is from. |
| A2 | "With no jq, 34 of the suite's 45 cases are red already, every one that expects a refusal": 33 expect a refusal; the 34th is the wiring case itself, and part of the red is the suite's own `payload` helper needing jq (research doc `:62`) | Docs | Mostly accurate | Iteration 1: fact-check claim 6 (executed) | for-author | — | ✅ Fixed in db8ec47e | — |
| A3 | "A fixture HOME breaks the wiring case's read of the real settings": only where `CLAUDE_CONFIG_DIR` is unset (`test/hooks/live-verify-gate.bats:283` at 67cbfe8c reads `${CLAUDE_CONFIG_DIR:-$HOME/.claude}`; research doc `:120`, `:173`) | Docs | Mostly accurate | Iteration 1: fact-check claim 15 | for-author | — | ✅ Fixed in db8ec47e | — |
| A4 | "About fifteen files … most with the unset too": sixteen files, eight with it; and one suite names `GIT_ATTR_NOSYSTEM` as the expected environment of a script under test (research doc `:295`) | Docs | Mostly accurate | Iteration 1: fact-check claim 22 | for-author | — | ✅ Fixed in db8ec47e | The candidate list's "two lines … and thirteen more files" got the same correction in the commit that adds this file, after the fix-drift check asked for the count. |
| A5 | The helper's header said a global diff driver "appl[ies] to the fixture and to the hook"; the hook turns textconv and external drivers off itself (`hooks/live-verify-gate.sh:111`, `:113`), so the claim overstated what the pin protects (`test/hooks/hermetic-git.bash:16-17`) | Test comment | Mostly accurate | Iteration 1: fact-check claim 28 | for-author | — | ✅ Fixed in db8ec47e | The bullet now names only a hooks path and a signing setting. |
| A6 | "test/scripts/ has its own copy of the first two lines" was ambiguous, and the helper's second line also sets `GIT_ATTR_NOSYSTEM`, which the copy does not (`test/hooks/hermetic-git.bash:25-26`) | Test comment | Mostly accurate | Iteration 1: fact-check claim 31 | for-author | — | ✅ Fixed in db8ec47e | — |
| A7 | "BATS_TEST_TMPDIR, which bats removes after the test": bats 1.8.2 removes it when the run ends (`test/hooks/hermetic-git.bash:29`) | Test comment | Mostly accurate | Iteration 1: fact-check claim 32 (executed) | for-author | — | ✅ Fixed in db8ec47e | — |
| A8 | "The hook reads a -F path relative to its own directory": relative to its working directory; the script itself lives in `hooks/` (`test/hooks/live-verify-gate.bats:68`) | Test comment | Mostly accurate | Iteration 1: fact-check claim 41 (executed) | for-author | — | ✅ Fixed in db8ec47e | The research doc's matching phrase too. |
| A9 | "GIT_CEILING_DIRECTORIES stops git's upward search at the temp root": the ceiling is the case's own `mktemp -d` directory (`test/hooks/log-usage.bats:164-165`) | Test comment | Mostly accurate | Iteration 1: fact-check claim 45 (executed) | for-author | — | ✅ Fixed in db8ec47e | — |
| A10 | db8ec47e's commit message lists the advisory rows it fixed as "C2 to C5, C7, C8" and counts six. Six critic findings were fixed, but they are five rows here (C2 to C5 and C7: the performance critic's second finding is folded into C2), and C8 is acknowledged, not fixed | Commit message | Mostly accurate (a message only) | Author's own check while writing this file, before the full pass | for-orchestrator-synthesis | — | Accepted-immutable | [auto: code-review] commit db8ec47e's message cannot be edited by a new commit; the row IDs in it were written before the rubric's rows were numbered. This row is the record, since the override log cannot be edited from this branch. |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The full-suite failure counts for four of the seven probes (a hostile global config, the global ignore and attributes files, the template directory, a system config) were not re-run by the fact-checker (research doc, section 3) | Iteration 1: fact-check claim 10 | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: the counts are from the author's runs. The new control case shows each of those settings breaks an unpinned repository, and the mutations show the pinned suites go red without each pin; a reviewer can re-run the probes from the table's settings. |
| C2 | "blocks when the -F message file lacks the trailer" passed whether or not the hook opened the file: an unread file also leaves the trailer missing (`test/hooks/live-verify-gate.bats`, that case; predates the branch) | Iteration 1: security 1 (executed mutation); fact-check claim 39; performance 2 | Informational | for-author | — | Fixed in db8ec47e: the case first shows the same file with the trailer passes. With the hook's file read removed it now fails. |
| C3 | `inner` took a skipped inner case as passed: bats exits 0 and still prints the plan line (`test/hooks/hermetic-git.bats`, `inner`) | Iteration 1: security 2; fact-check claim 37 | Informational | for-author | — | Fixed in db8ec47e: `inner` refuses `# skip` in the inner output (mutation M5 in the research doc). |
| C4 | The temp path, which comes from the caller's `TMPDIR`, was written into a shell script's text and a gitconfig value; an odd character there could make the hostile hook inert, so the hostile-run cases would pass on nothing (`test/hooks/hermetic-git.bats`, `refusing_hook` and `hostile_git`) | Iteration 1: security 3 | Informational | for-author | — | Fixed in db8ec47e: the script's text is fixed and reads its log path from `CALLER_HOOK_LOG`; the config is written with `git config -f`. |
| C5 | Nothing showed the hostile settings still break an unpinned run; if one stopped biting, three cases would stay green while testing nothing (`test/hooks/hermetic-git.bats`) | Iteration 1: security 4 | Informational | for-author | — | Fixed in db8ec47e: a control case tries each setting alone on a plain repository (mutations M6a, M6b). |
| C6 | The wiring case still skips when there is no `settings.json` at all, so a container whose settings file never appeared reads as a skip here and a warning in the health check (`test/hooks/live-verify-gate.bats`, the wiring case) | Iteration 1: security 5 | Informational | for-orchestrator-synthesis | — | Acknowledged: the branch narrowed this case's skips from three to one. Failing there needs a reliable sign of a wired container; it is listed under "For the dev cycle" in the research doc. |
| C7 | A failing inner log-usage case left its `mktemp -d` directory in the caller's temp root: the hostile-run cases did not redirect the inner run's `TMPDIR` (`test/hooks/hermetic-git.bats`; `test/hooks/log-usage.bats`, the detached-checkout case) | Iteration 1: performance 1 (reproduced) | Low | for-author | — | Fixed in db8ec47e: `inner` gives every inner run a temp root under the outer case's own (mutation M7). The further step, moving log-usage's inline `rm -rf "$dir"` into a teardown, is Won't-Fix here. Reason (the override log cannot be edited from this branch): it predates the branch and matters only when a fixture command fails in a direct run. |
| C8 | The pin lists what git 2.39.5 reports plus five named settings; a later git's `GIT_ATTR_SOURCE` is not among them and could turn a comment-only case red (`test/hooks/hermetic-git.bash`) | Iteration 1: security, untested bypass candidates | Informational | for-orchestrator-synthesis | — | Acknowledged. Revisit trigger: the image's git reaches 2.40 or later; check then whether `git rev-parse --local-env-vars` lists it, and add it to the pin if not. |

---

## ↩️ Considered Overrides

Rows lifted from `docs/reviews/override-log.md` that matched the current diff per the
Step 3.5 scan. Each row records how the current run treated the prior call.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/build-loop-u2a1` / 2026-10-06 | Other suites still write fixture commits into an inherited GIT_DIR (`test/merge-safety.bats:20-24` and four more) | 🟢 Consider → Defer | "Outside this unit's files; predates it." Its trigger is the next edit of one of those suites. | Not applicable to the files here, same fault: this branch fixes it for the three hook suites. The named suites are untouched and stay deferred. |
| `feat/build-loop-u2a1` / 2026-10-06 | Each test's setup starts git once for `--local-env-vars` | 🟢 Consider → Won't-Fix | "Within run-to-run noise; the list comes from the git in use, which a hard-coded list would not." | Inherited. The performance critic measured the new pin at about 4.7 ms a call (about 0.9 s over the three suites) and filed no finding. |
| `feat/build-loop-u2a1` / 2026-10-06 | Each suite copies the `unset` line; `test/lib/hermetic-env.bash` is the shared place for a `pin_hermetic_git` helper | 🟢 Consider → Defer | Its trigger: when the first of the named suites is edited, add the helper there. | Departs in place only: the helper has that name but sits in `test/hooks/`, because this brief's paths end there. The move is proposed under "For the dev cycle" in the research doc, citing this row. |
| `feat/build-loop-u2a1` / 2026-10-06 | `fixture-git-env.bats` is tagged fast but each test runs a nested bats | 🟢 Consider → Won't-Fix | "0.7 s per suite run fits run-tests.sh's fast budget." | Not re-flagged: the new nested-run suite is tagged slow, which the performance critic found right for its 5 to 8 seconds. |

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.
Every row carries `Evidence` and has passed the Confirmed-Good cross-check — see
[Confirmed Good is a claim, not an output](#confirmed-good-is-a-claim-not-an-output).

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| No file under `hooks/` changed between 7280404f and 67cbfe8c | ✅ Confirmed | `git diff 7280404f HEAD -- hooks/ \| wc -l` → 0; `git diff --name-only main...HEAD` lists the research doc and five `test/hooks/` files. FC claim 24 (executed) | Fact-check | for-orchestrator-synthesis |
| At 67cbfe8c, every suite under `test/hooks/` passes with an inherited `GIT_DIR` and `GIT_INDEX_FILE` naming a victim repository, and the victim is unchanged; at 7280404f the same run fails 82 cases and the victim goes from 1 commit and 1 ref to 41 and 3 | ✅ Confirmed | The run `env GIT_DIR=<victim>/.git GIT_INDEX_FILE=<victim>/.git/index bats test/hooks/` against exports of both commits: `not ok: 0; ok: 247` with `victim after: 1 commits, 1 refs`, and `not ok: 82; ok: 160` with `victim after: 41 commits, 3 refs`. FC claim 1 (executed) | Fact-check | for-orchestrator-synthesis |
| In each of the three suites the pin runs before the suite's first git command, and nothing the suite does later undoes a pinned variable | ✅ Confirmed | `test/hooks/live-verify-gate.bats:52` `pin_hermetic_git` before `:55` `make_repo "$REPO"`; `test/hooks/log-usage.bats:24` first statement of `setup()`; `test/hooks/guard-trusted-writes.bats:42` last statement of `setup()`, after which nothing runs git; a grep of the three suites for `unset`, `export`, `XDG` and `GIT_*=` finds only a local `git config --unset` and per-command `GIT_CEILING_DIRECTORIES=` prefixes. FC claim 33 (static; scope covers the row, which is limited to these three suites) | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved. One note: the security report cited `test/hooks/hermetic-git.bats` and `test/hooks/hermetic-git.bash` by line numbers above 500, which are positions in the shared diff file it was given, not in those files (111 and 37 lines at 67cbfe8c). Each quote was found in the named file: the hook script's `printf` at `hermetic-git.bats:39`, the gitconfig `printf` at `:56`, the `inner` check at `:32`.

---

## ⏭️ Skipped Core Critics

Core critics downgraded by the Stage 1.5 critic gate (diff-shape skip and/or absence of
corroborating fact-check evidence). This section makes coverage limits auditable across runs.

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public API surface touched | `git diff --stat main...HEAD` at 67cbfe8c: five files under `test/hooks/` and one working doc; the one new function, `pin_hermetic_git`, is a test helper loaded only by suites in that directory; no fact-check claim cites API drift. |

Also not run: tech-debt-triage, a contextual critic. Its trigger is more than 500 changed lines; the branch had 600, of which 401 were the research doc and 199 were code in five test files.

---

## 🧩 Composition check

Multi-source co-located clusters found by the Fragment-Composition cross-check, with
the forced question's disposition for each.

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `test/hooks/live-verify-gate.bats:66-73` | A8 (fact-check claim 41), security's routed endorsement of the `../msg` form | distinct defects: one is a wording fix to the comment, the other endorses the code beside it; no shared root. |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
