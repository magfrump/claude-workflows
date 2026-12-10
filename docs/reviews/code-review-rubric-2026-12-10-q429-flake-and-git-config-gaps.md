Commit: 38555170
Loop closed at 38555170
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** full branch `f54fe7db..38555170` (branch `test/q429-flake-git-config-gaps`; test-only code: `test/scripts/board.bats`, `test/hooks/hermetic-git.bats`, `test/cc-isolated-functions.bats`, plus the research doc) | **Reviewed:** 2026-12-10, pass 1 (`--loop-pass`, k=1, at d60148b1) and the final confirming pass (k=3 fact-check at 1375ffa9, full panel at 38555170) | **Status: 🟢 PASSES** — 0 red, 0 amber open; single-sample review; absence of findings is not an attestation

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `test/hooks/hermetic-git.bats:135-136` says the network tools are shimmed "as CLAUDE.md asks"; CLAUDE.md asks for setup(), and the case shims in its body. Same wording issue at `test/cc-isolated-functions.bats:2163-2165` ("so neither depends on setup() doing it"). | Docs | Mostly Accurate | Fact-check + api-consistency F3 | for-author | — | ✅ Fixed in 1375ffa9 | Both comments now say the shims are in the case body, not setup(), so the rest of the suite is unchanged. |
| A2 | `test/hooks/hermetic-git.bats:148` calls the control "unpinned"; setup() already pinned, and only GIT_CONFIG_GLOBAL is replaced. | Docs | Mostly Accurate | Fact-check | for-author | — | ✅ Fixed in 1375ffa9 | The comment now says the owner's global config replaces the pin's /dev/null and setup() pinned the rest. |
| A4 | The research doc said the hostile-caller cases' refusing hook "shows only as a failed inner case"; it also logs, and `caller_untouched` checks the log (`test/hooks/hermetic-git.bats:51`, `:89`). | Docs | Incorrect (high, doc only) | Fact-check final r1 | for-author | — | ✅ Fixed in 38555170 | "only" dropped; the log check is named. |
| A5 | Research doc wording: `hermetic-git.bash:40` (is `:42`); the health-check failures attributed to the docs/ case too (only the W case failed); "three lines" were the only `ls -lR` comparisons (three pairs; other clock-safe `ls` comparisons exist). | Docs | Mostly Accurate | Fact-check final r1-r3 | for-author | — | ✅ Fixed in 38555170 | Each sentence corrected. |
| A3 | `test/scripts/board.bats:447-448` says ls's default prints a time "only for an mtime not in the future"; it also prints the year for one older than about six months. | Docs | Mostly Accurate | Fact-check | for-author | — | ✅ Fixed in 1375ffa9 | The comment now names both conditions. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The global-hooksPath scan case (`test/cc-isolated-functions.bats:2177-2192`) never checks that git sees its setting, so it would stay green if the setting stopped taking effect. | security F1 | Informational | for-author | — | Fixed in 1375ffa9 (a `--show-scope` assertion, as the system case has) |
| C2 | The system-config case covers only `core.hooksPath`; the build-loop-fixtures copy of the pin (`test/lib/build-loop-fixtures.bash:15-16`) is not run under the owner's shape. | security F2 | Informational | for-orchestrator-synthesis | — | Deferred (research doc, For the dev cycle; outside this brief's Paths) |
| C3 | The new shims use the message `a network tool ran:` where board.bats uses `a network tool was called:`. | api-consistency F1 | Minor | for-author | — | Fixed in 1375ffa9 |
| C4 | The shim block is written twice (a helper in cc-isolated-functions.bats, inline in hermetic-git.bats); a shared helper in `test/hooks/hermetic-git.bash` could serve both. | api-consistency F2 | Minor | for-author | 2026-12-08 helper row (Won't-Fix on changing the shared helper) | Won't-Fix: hermetic-git.bash pins git settings, and a network shim is a different concern; recorded in the research doc |
| C5 | The `(C4)` label in hermetic-git.bats's case name is not explained in that file. | api-consistency F4 | Informational | for-author | — | Fixed in 1375ffa9 (the comment names the rubric) |
| C6 | board.bats has six identical copies of the listing command and nothing enforces the "share this style" comment. | api-consistency F5 | Informational | for-orchestrator-synthesis | — | Deferred (research doc, For the dev cycle) |
| C7 | Commit d60148b1's message omits ls's six-month rule (a loop record). | Fact-check | Mostly Accurate (loop record) | for-author | — | Acknowledged: commit messages are not rewritten; the comment carries the corrected wording |
| C9 | Commit c1bedf38's message calls the control "unpinned" (a loop record). | Fact-check final r1 | Mostly Accurate (loop record) | for-author | — | Acknowledged: the test comment is correct since 1375ffa9 |
| C10 | hermetic-git.bats's control comment ("The three cases after this one", `:93`) and header now sit beside a case that is not one of them (already off by one before this branch). | api-consistency final F1 | Minor | for-author | — | Deferred: a comment/order edit for the next touch of the suite; research doc, For the dev cycle |
| C11 | The two C4 scan cases split the `(e)` group in cc-isolated-functions.bats. | api-consistency final F2 | Informational | for-author | — | Deferred: same reason as C10 |
| C12 | The research doc's Checks section held a placeholder at review time. | Fact-check final r1, r2; api-consistency final | Informational (loop record) | for-author | — | Fixed in the final change |
| C8 | The "3 of 150" flake rate in d60148b1's message is a record of a past run; the mechanism itself reproduced. | Fact-check | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: the runs are in the research doc |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/q439-hermetic-git` / 2026-12-08 | No test models a global `core.hooksPath` outside the checkout; none sets `GIT_CONFIG_SYSTEM` (security I1, I2) | 🟢 Consider → Defer | Coverage gaps the branch did not open | This branch closes it: three new cases. |
| `fix/q439-hermetic-git` / 2026-12-08 | The suite unsets `GIT_TEMPLATE_DIR` after the helper sets it | 🟢 Consider → Won't-Fix | Changing the shared helper reaches five other suites | Inherited; this branch leaves the helper unchanged (C4 follows the same reasoning). |
| `fix/q439-hermetic-git` / 2026-12-08 | The inherited-GIT_DIR row's trigger fired for cc-isolated-functions.bats | 🟡 Must-Address → Fixed elsewhere | hermetic-git.bats models it | Inherited; not re-flagged. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Each C4 case fails against the mutant its commit names (helper without `GIT_CONFIG_GLOBAL=/dev/null`; scan skipping `.git/hooks` under a global hooksPath; scan reading `--global` only), and passes unmutated | ✅ Confirmed | executed in a scratch copy: failures at `hermetic-git.bats:159`, `cc-isolated-functions.bats:2188`, `:2215` | Fact-check (executed) | for-orchestrator-synthesis |
| `--time-style=+%s.%N` makes the listing comparison stricter: a same-size rewrite within the minute is caught, which the default style missed | ✅ Confirmed | executed probe; `test/scripts/board.bats:451` — `ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out"` | security (executed) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | Span | Fragments | Disposition |
|---|---|---|---|
| `test/hooks/hermetic-git.bats` | 132-160 | A1, A2, C3, C4, C5 | distinct defects: each is a separate comment or naming point |
| `test/cc-isolated-functions.bats` | 2163-2192 | A1, C1, C3, C4 | distinct defects: wording, a missing precondition assertion and naming |
