Commit: d8faba25
Fact-check runs: 1, 1, 3
# Code Review Rubric

**Scope:** pass 1 `main...HEAD` (full branch); pass 2 `a1d52f7a..dcbac065` (iteration 1's fixes), both `--loop-pass`; pass 3 final confirming pass, full branch at d8faba25, k=3 | **Reviewed:** 2026-12-01 | **Status: ✅ PASSES REVIEW** — 0 red; 14 amber rows, none open (12 fixed, 2 accepted-immutable commit-message rows); single-sample review; absence of findings is not an attestation

Delivery mode: inline (one shared block, read from a file by every agent). Critics: security-reviewer, performance-reviewer, api-consistency-reviewer (opus). No contextual critic matched. Stage 2.5 skipped (loop pass).

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | none | — | — | — | — | — | — | — |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Research doc says code under `runs/` is "under 900 lines in all"; it is about 1,590 (sh+py 857) | Docs | Incorrect (high, doc only) | Fact-check claim 5b | for-author | — | Fixed | Figure corrected in the research doc's Findings and Design choices |
| A2 | Research doc says `skills/dev-cycle/SKILL.md` line 286's "outside `docs/`" is the review-record gate; it is the release question's path list | Docs | Incorrect (high, doc only) | Fact-check claim 10b | for-author | — | Fixed | Reworded; conclusion unchanged |
| A3 | The glob's one-level `*` is unpinned: dropping `glob` or widening `*` to `**` leaves every test green | Tests | Mostly Accurate / Informational | Fact-check claim 8 + api-consistency F7 (escalation) | for-author | — | Fixed | Case 3 adds `test/skills/a/b/output/x.md`, expects 16; both mutations now fail case 3 |
| A4 | Step 1a's rule ("a directory that holds only such output") disagrees with `runs/`, which also holds harness scripts and corpus fixtures; "small" understates them | Docs / contract | Mostly Accurate + Minor + Informational | Fact-check claim 20 + api-consistency F3 + security F1 (composed X1) | for-author | q085 row (2026-09-28): Inherited | Fixed | Rule restated as "the record of an eval or review run rather than code the harness ships", naming scripts and corpus fixtures as read by review but not counted |
| A5 | Commit a1d52f7a's `Size:` line does not state the unit's count (86) | Records | Mostly Accurate | Fact-check claim 25 | for-author | — | Fixed | Merged commit message cannot be edited; the fix commit's `Size:` line gives the real count |
| A7 | Step 1a's `runs/` parenthetical under-names its code: review probes (`.mjs`) and merge tooling (`fc_*.py`) are neither harness scripts nor corpus fixtures; "harness" also meant shipped code earlier in the same sentence | Docs / contract | Mostly Accurate + Informational | Fact-check pass 2 claim 8 + api-consistency pass 2 F2 + security pass 2 #2 | for-author | — | Fixed | Now "the run scripts, probes and corpus fixtures of those runs" |
| A8 | Research doc recorded `Failure-pattern grep: no matches found` while the named grep returns FP-068 (unrelated) | Docs | Incorrect (high, doc only) | Fact-check final M1 (r1 Incorrect, r2+r3 MA) | for-author | — | Fixed | Now `FP-068 (unrelated; see below)` |
| A9 | Commit a1d52f7a's body says both directories "hold only such output"; `runs/` holds run code | Records | Incorrect (commit message) | Fact-check final M2 (r3 Incorrect, r1 MA) | for-author | — | Accepted-immutable | A merged commit's message cannot change without a rewrite; step 1a was corrected in dcbac065 and a0d39980, and the marker body says so |
| A10 | Commit a1d52f7a's `Size:` line (0, not 86), re-found | Records | Mostly Accurate | Fact-check final M3 (all three) | for-author | — | Accepted-immutable | Same as A5; later `Size:` lines (96, 93) verified |
| A11 | Research doc: 58efb632's counted lines described as "runner" changes; they are eval-helper, bats, expected-verdict, criteria and fixture changes | Docs | Mostly Accurate | Fact-check final M4 | for-author | — | Fixed | Row reworded |
| A12 | The `top` anchoring was unpinned: the test ran the count only from the repo root | Tests | Mostly Accurate | Fact-check final M5 (r2; r1, r3 note the gap) | for-author | — | Fixed | `run_count` runs from a subdirectory; dropping `top` from an exclusion now fails case 2 |
| A13 | `GIT_LITERAL_PATHSPECS=1` (and `BASH_ENV`) survive `pin_hermetic_git` and turn the suite red; comment overclaimed | Tests | Mostly Accurate + Informational | Fact-check final M6 + security final #1 (test side) | for-author | — | Fixed | Setup unsets the four `GIT_*_PATHSPECS` and `BASH_ENV`; comment narrowed to "repo-local git env"; suite passes under `GIT_LITERAL_PATHSPECS=1` |
| A14 | Research doc: "harness scripts and shims" includes merge tooling | Docs | Mostly Accurate | Fact-check final M7 | for-author | — | Fixed | "run scripts, shims and merge tools" |
| A6 | The new bats fixture does not shield git from the caller (inherited `GIT_DIR` wrote commits into another repo in a probe; global config could break setup) | Tests | Inconsistent | api-consistency F2 | for-author | — | Fixed | `unset $(git rev-parse --local-env-vars)`, `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` in `setup()`, as `test/scripts/questions-counts.bats` does |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | chat-synthesis rule 2 still restated a partial exclusion list ("review artifacts and generated output") | api-consistency F1 | Minor | for-author | — | Fixed (clause dropped; pointer only) |
| C2 | Exact-output assertions without the locale pin | api-consistency F4 | Minor | for-author | — | Fixed (`load lib/hermetic-env`, `pin_hermetic_locale`) |
| C3 | Doc path hard-coded where sibling suites use an overridable `WORKFLOW_DIR` | api-consistency F5 | Informational | for-author | — | Fixed |
| C4 | Decision-log row 62 still says "counted outside `docs/`" | api-consistency F6 | Informational | for-orchestrator-synthesis | — | Deferred (research doc's "For the dev cycle"; `docs/decisions/` is the cycle's) |
| C6 | The test's git shield missed the caller's XDG ignore/attributes files and `GIT_TEMPLATE_DIR` hooks (a global `runs/` ignore let a removed exclusion pass) | security pass 2 #1 (Low) + api-consistency pass 2 F1 (Minor) | Low | for-author | — | Fixed (the repo's own `pin_hermetic_git` helper replaces the inline pair; probe: mutation plus a global `runs/` ignore now fails) |
| C7 | The count prints 0 under an inherited `GIT_LITERAL_PATHSPECS=1` (fails open); `GIT_ICASE_PATHSPECS=1` also drops `Runs/` (pre-existing: main's line already began with `':(top)'`) | security final #1 | Informational | for-author | — | Won't-Fix (no traced path puts the variable into a session running pr-prep; revisit if a launcher exports it into a session's environment) |
| C8 | The suite loads `test/hooks/hermetic-git.bash`, whose header names only test/hooks/ callers | api-consistency final F1 | Informational | for-author | — | Deferred (marker body asks the cycle for a roadmap line to move the helper to test/lib/) |
| C5 | A `.gitattributes` `-diff` marking zeroes a path's count (pre-existing; needs planted attributes, S1 out of scope) | security F2 | Informational | for-author | — | Won't-Fix (pre-existing, hostile-author class; revisit if an honest unit is found with `-diff` on code) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `review/q085` / 2026-09-28 | Excluding all of `docs/` from the size gate also drops non-markdown files there | 🟢 Consider → Won't-Fix | "No script, hook or test runs them, and they are still reviewed; the cap is a review-size control, not a security boundary. Revisit if code that runs is added under `docs/`." | Inherited by analogy for `runs/` (security F1): host-run scripts there are run by hand, not by a hook or test, and review still reads them; the step 1a sentence now says so. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The pathspec excludes only root `docs/`, root `runs/` and `test/skills/<one dir>/output/**` | ✅ Confirmed | executed in a scratch repo: `runsx/`, `sub/runs/`, `test/output/`, `scripts/output/`, `test/skills/output/`, `test/skills/foo/outputs/`, `test/skills/a/b/output/` all still count | Fact-check claim 21 (executed) | for-orchestrator-synthesis |
| Past units: the four data-only units drop to 0, the board split (code) stays at 928 | ✅ Confirmed | `git diff --numstat <c>^1 <c> -- <pathspecs>` for 19650997, 4f1e4150, eddcaf16, 358c2332, 58efb632, 7df8055c | Fact-check claim 2 (executed) | for-orchestrator-synthesis |

---

## 🧩 Composition check

| Cluster | Span | Fragments | Disposition |
|---|---|---|---|
| final: `test/pr-prep-size-gate.bats` setup and `workflows/pr-prep.md` count line | setup, :91 | fact-check M6, security #1 | distinct defects: the test-side false red (A13) and the doc-side fail-open (C7) have separate fixes |
| pass 2: `workflows/pr-prep.md` step 1a `runs/` parenthetical | :86 | fact-check claim 8, api-consistency F2, security #2 | distinct defects: each states the wording gap completely (merged into A7) |
| pass 2: `test/pr-prep-size-gate.bats` setup | :12-16 | security #1, api-consistency F1 | distinct defects: both state the same gap and fix completely (merged into C6) |
| `workflows/pr-prep.md` step 1a sentence | :86 | fact-check claim 20, api-consistency F3, security F1 | composed → X1 (in A4): the sentence's "holds only such output" test is false for `runs/`; state the rule the list follows (run record, not shipped code) |
| `test/pr-prep-size-gate.bats` case 3 | :60-68 | fact-check claim 8, api-consistency F7 | distinct defects: both state the same gap completely (merged into A3) |

## ⏭️ Skipped Core Critics

None.
