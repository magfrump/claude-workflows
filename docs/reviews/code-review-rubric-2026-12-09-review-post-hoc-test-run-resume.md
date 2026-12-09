Commit: f70d17e1
Loop closed at f70d17e1
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `--range f975ba97cb2c^1..f975ba97cb2c` (post-hoc review of the hand merge of `feat/test-run-resume`), limited to `scripts/`, `test/`, `guides/test-hermeticity.md` and the Q-429 hunk of `docs/working/questions.md`; the merge's `docs/reviews/*` files are earlier review records, context only. Loop pass 1 (`--loop-pass`, k=1, at 8289e352), delivery mode self-read; final confirming pass over `main...HEAD` at f70d17e1 (k=3, docs-only diff). | **Reviewed:** 2026-12-09 | **Status: 🟡 PASSES WITH CONCERNS** — 0 red, 5 amber: A1, A2 with a revisit trigger; A3-A5 (wording found by the confirming pass) fixed in the closing commit, doc-only (single-sample review; absence of findings is not an attestation)

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | None | — | — | — | — | — | — | — |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The `--resume` help (`scripts/run-tests.sh:39-40`) says it runs "only the tests of its files its log holds no result for". A test whose only line is an unresolved `status-filtered failed` line is counted as a result (a pass) by the runner and the report, but bats' `missed` filter ignores other filters' lines (`bats-exec-suite:250`) and re-runs it. Executed (E6). Reachable only after a log of the chain is deleted by hand; the cost is one re-run of a test that passed. The same seam is api-consistency F4, architecture F3, tech-debt TD2. | Docs | Mostly accurate (help text) | Fact-check Claim 13a | for-author | — | Acknowledged | Revisit trigger: fix the help clause with the C21 change (the rubric of 2026-12-08 defers it to the next change of the partial rule or the last-run format), or when `run-tests.sh`'s `--resume` help is next edited. |
| A2 | `GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1063`) matches all of `^scripts/lib/`, so `scripts/lib/run-log.sh`, used only by the test runner and the report, counts as the gate's own code: a later fix to it is refused self-merge (`floor()`, `FLOOR_WHY=gate`) and the image check counts it as gate drift (Q-432's text was rewritten for it, `docs/working/cycles/cycle-2026-12-09.md:9`). `log-format.sh`, `md-utils.sh`, `skill-paths.sh` and `preflight.sh` already have the same mismatch (eight with the `board-*` libraries, if `scripts/board.sh` is not gate code; corrected after the confirming pass, A5). | Architecture | Coupling | architecture-review F1 | for-author | — | Acknowledged | Out of this brief (its Out of scope excludes redesign; moving the file or narrowing GATE_CODE is a choice for the cycle). Revisit trigger: the next change to `scripts/lib/run-log.sh`, or the next edit of GATE_CODE; named in this branch's handoff marker for the cycle to route. |
| A3 | The research doc and f70d17e1's body give pass 1's fact-check as "33 claims: 30 Verified", its report's header; its body holds 35 sections (13a-c, 27a-b): 32 Verified, 1 Mostly accurate, 2 Unverifiable. | Records | Mostly accurate | Fact-check final pass (Claim 1; r1, r2, r3 all MA) | for-author | — | Fixed (research doc, closing commit, doc-only); Accepted-immutable (f70d17e1's body) | — |
| A4 | The research doc said the escaped A11 cell "renders the same in GitHub Markdown"; it renders as `\|\| true`, which the unescaped row did not. | Docs | Mostly accurate | Fact-check final pass (Claim 2; r2 MA, r1 and r3 V) | for-author | — | Fixed (research doc, closing commit, doc-only) | — |
| A5 | A2's "three other libraries" share the GATE_CODE mismatch; `preflight.sh` is a fourth (eight with the `board-*` libraries). | Docs | Mostly accurate | Fact-check final pass (Claim 3; r3 MA, r1 and r2 V) | for-author | — | Fixed (A2 row and research doc, closing commit, doc-only) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `--failed`'s per-flag help (`scripts/run-tests.sh:35-38`) does not list its new exit 1 for an unresolved log; `--resume`'s does, and "Resumed logs" states the rule. | api-consistency F1 | Minor | for-author | — | 🟢 Open |
| C2 | When every remaining file of a resumed run is now report-gated, `--resume` announces a resume, says "No runnable test files after report-gating for category: all" (a category it takes no flag for), exits 0, and the report keeps advising `--resume`. Executed. | api-consistency F2 | Informational | for-author | — | 🟢 Open |
| C3 | `--resume` prints two `===` banners (`scripts/run-tests.sh:352`, `:489-490`); other modes print one. | api-consistency F3 | Informational | for-author | — | 🟢 Open |
| C4 | The report's bad-argument message is only "Usage: $0" (`scripts/test-run-report.sh:31`); sibling scripts name the argument. | api-consistency F5 | Informational | for-author | — | 🟢 Open |
| C5 | `.bats/last-run` reads its header by key but its file list by position (`sed '1,2d'`); a third header key would read as a file. | architecture F2 | Minor | for-author | C21 (2026-12-08, deferred) | Deferred (with C21) |
| C6 | The library returns bats' raw states, so "an unresolved `status-filtered failed` line is a pass" lives in the report's regex and a runner comment (the A1 seam). | architecture F3 | Minor | for-author | C21 | Deferred (with C21) |
| C7 | Both scripts hard-code the `.bats/` paths; if the runner's log moves, the report says the run "left no log". | architecture F4 | Minor | for-author | — | Deferred (with C21) |
| C8 | `run-log.sh` copies bats 1.8.2 internals; the image installs bats unpinned, so a version change goes unchecked (degrades to encoded names or a refused "partial"). | architecture F5; tech-debt TD1 | Informational | for-author | — | Deferred (revisit when the base image's bats changes) |
| C9 | Every file `run-tests.sh` sources must be copied in two suites' fixtures (`test/scripts/run-tests.bats:19-20`, `test/skills/eval-helpers-gating.bats:13-15`); a missed copy fails loudly. | architecture F6; tech-debt TD6 | Informational | for-author | — | 🟢 Open |
| C10 | `prev-log=` from `.bats/last-run` is joined to the log dir with no basename check; a hand-edited `../x` makes the fold and report read an outside file (read only; worst case a wrong verdict). | security F1 | Informational | for-author | — | 🟢 Open (out of the S1 threat model) |
| C11 | `--resume`'s exit status covers only the tests it re-ran, and it exits 0 on a complete log that holds failures; documented, and no gate reads it. | security F2 | Informational | for-author | — | 🟢 Open |
| C12 | Recorded and unresolved counts are computed in three places (`run-log.sh:76-78`, `run-tests.sh:316-318`, `test-run-report.sh:67-71`). | tech-debt TD3 | Informational | for-author | C21 | Deferred (with C21) |
| C13 | `scripts/run-tests.sh` grew from 453 to 538 lines, past the 500 at which constraint S8 lists files that must not grow; it is not on that list. | tech-debt TD4 | Informational | for-author | C12 of 2026-12-08 | 🟢 Open |
| C14 | The test helper `report()` copies `in_runner`'s PATH scrub, and `hang_fixture` is a conditional copy of `sleeper_fixture`. | tech-debt TD5 | Informational | for-author | — | 🟢 Open |
| C15 | Two residues of the fact-check: the report encodes non-ASCII failed names in its own locale, so under another locale than the run's they show encoded (Claims 11, 22); the Q-429 command fails on a checkout with no `.bats/` yet (Claim 28; the host checkout has it). | Fact-check (Scope residues) | Informational | for-author | — | 🟢 Open |
| C17 | `scripts/run-tests.sh:69` still says the runner's own single `bats --count` "adds about 5 s to a full run"; it predates the merge and is not what the 2026-12-08 row A8 named, but the research doc's case-sensitive `rg 'About 5'` did not see it. | Fact-check final pass (annotation, r1+r2+r3) | Informational | for-author | — | 🟢 Open (research doc's A8 row reworded) |
| C16 | The report measured 4.87 s on a fixture with failures over many files, not C17's 2.4 s; bounded near 6 s by the file count. | performance (Overall Assessment) | Informational | for-author | C17 of 2026-12-08 (Won't-Fix) | 🟢 Open (number for C17; decision stands) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/u1-run-tests` / 2026-09-28 (C7) | Run logs never pruned | 🟢 → Won't-Fix | logs small, gitignored | Inherited; the `unresolved` verdict refuses a broken chain. |
| `feat/u1-run-tests` / 2026-09-28 (C9) | GNU `find -printf`, bash ≥ 4.4 | 🟢 → Won't-Fix | GNU/bash 5 only | Inherited. |
| `feat/u1-run-tests` / 2026-09-28 (F1 remainder) | Failing `teardown_file` hides failures | 🟡 → Acknowledged | documented limit | Inherited. |
| `feat/u1-run-tests` / 2026-09-28 (K6) | Leftover process keeps `.bats/lock` | 🟢 → Won't-Fix | intended | Inherited. |
| `feat/u1-run-tests` / 2026-09-28 (K8, K9) | setup_suite lookup in `.bats/`; report-gated suite left out of `--failed` | 🟢 → Defer / Won't-Fix | none exists; NOT RUN lists it | Inherited; C2 is a distinct `--resume` case. |
| `feat/run-tests-jobs` / 2026-09-30 | Unknown-flag exit 1 vs usage exit 2 | 🟢 → Won't-Fix | predates | Inherited; not re-flagged. |
| `feat/test-run-resume` / 2026-12-08 (C8, C11, C12, C13) | Report reads without the lock; per-file totals from files now; two booleans; 5f42828d message | 🟢 → Won't-Fix | documented / optional / a record | Inherited; C13 here is the file-size side of C12. |
| `feat/test-run-resume` / 2026-12-08 (C17, C19, C21, C22) | Report speed; report/runner gaps; label repeats the count; banner and mktemp | 🟢 → Won't-Fix / Deferred | rubric of 2026-12-08 | Inherited; C5-C7, C12 join C21; C16 updates C17's number. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The test-line patterns and the name encoder match bats 1.8.2's | ✅ Confirmed | Fact-check Claims 9, 11 (executed): `RUN_LOG_TEST_RE`, `RUN_LOG_TEST_RE_COMMENT` string-identical to `bats-preprocess`; encoder output identical on 8 names in 2 locales; Claim 10: `run_log_count` equals `bats --count` on all 138 repo files | Fact-check | for-orchestrator-synthesis |
| The fold's temp file is outside the log dir, removed on failure, and keeps the log's mode | ✅ Confirmed | Fact-check Claim 17 (executed, E5): `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` (`scripts/run-tests.sh:306`); fold failure left no temp file, mode 600 kept | Fact-check | for-orchestrator-synthesis |
| The report's stop advice holds outside confinement | ✅ Confirmed | Fact-check Claims 25, 31 (executed, E3, E4): leaf kill records the test and goes on; TERM to bats alone keeps the lock; TERM to the group frees it and keeps the log; SIGINT deletes the log | Fact-check | for-orchestrator-synthesis |

Endorsements routed by security (3) and performance (4) are pending execution verification: Stage 2.5 does not run on a `--loop-pass`.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

Pass 1: all core critics ran. Final confirming pass (f70d17e1): security-reviewer, performance-reviewer and api-consistency-reviewer skipped, and the contextual tech-debt-triage (diff over 500 lines) not dispatched.

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | Diff is copy-only; no string in a shell, path, auth or error context | `git diff --stat main...HEAD`: only `docs/reviews/*.md` and the research doc; no fact-check claim in the domain |
| performance-reviewer | Diff is copy-only with no logic changes | same |
| api-consistency-reviewer | No public surface touched | same |
| tech-debt-triage (contextual) | Its line count is review records and a research doc; it reviewed the code in pass 1 | same |

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/run-tests.sh:39-40, 316-317`, `scripts/test-run-report.sh:68-69` | FC Claim 13a (A1), api-consistency F4, architecture F3 (C6), tech-debt TD2 | distinct defects: architecture F3 already states the shared seam (raw states out of the library); the others are its symptom in help text |
| 2 | `scripts/run-tests.sh:35-43` | api-consistency F1 (C1), FC Claim 13b | distinct defects: 13b verifies `--resume`'s list; F1 is `--failed`'s list |
| 3 | `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:52-61` (final pass) | final FC Claims 1-3 | distinct defects: three unrelated wording errors, one source |

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
