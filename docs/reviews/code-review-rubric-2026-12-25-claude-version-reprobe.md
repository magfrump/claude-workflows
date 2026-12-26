Commit: c17bc193
Loop-pass short-circuit: used at 78c604cf
Fact-check runs: 1, 3
# Code Review Rubric

**Scope:** `main...HEAD` on `feat/claude-version-reprobe` (iteration 2, full branch, full panel; iteration 1 was full branch, fact-check only) | **Reviewed:** 2026-12-25 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Every red and amber row was found by a pass and fixed after it; the next pass reads the fixes.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The script says it tells whether the write guard still works, but no stored row depended on the guard: with it removed, all 15 `shipped-*` verdicts stayed the same in the two modes tried, because a deny rule refuses the same calls. A guard gone silent would print `match`. | Behaviour | Incorrect (high) | Fact-check pass 1, claim 21b, executed | `scripts/claude-version-reprobe.sh:2` | for-author | — | ✅ Fixed in eb7baf91 |
| R2 | A refused write to an `x/../file` path that landed was not seen, since the check opened the raw spelling and no folder `x` exists: the run printed `match`. All 7 such rows. | Behaviour | Incorrect (high) | Fact-check claim 1, executed | `scripts/claude-version-reprobe.sh:159` | for-author | — | ✅ Fixed in 82b858c8 |
| R3 | A file write that worked read as OTHER, not RAN, on such a path or when a later call overwrote the file. | Behaviour | Incorrect (high) | Fact-check claim 2, executed | `scripts/claude-version-reprobe.sh:160` | for-author | — | ✅ Fixed in 82b858c8 |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The watch line's list of changes that weaken a guard left out DENIED to OTHER, which 7 of 12 rows became with the rules gone; the rule lived in prose and not in the script. | Fact-check + Architecture | Incorrect (doc) / Coupling | Fact-check claim 3, architecture 2 | for-author | — | ✅ Fixed in 82b858c8 | The script now prints `weaker:` itself. |
| A2 | The watch line said that nothing is known on `could not run`, while the lines above can name a weakened guard. | Fact-check | Incorrect (doc) | Fact-check claim 4 | for-author | — | ✅ Fixed in 82b858c8 | — |
| A3 | The `mode-default` and `mode-plan` ask rows cannot show a dropped ask. | Fact-check | Incorrect (doc) | Fact-check claim 5 | for-author | — | ✅ Fixed in 82b858c8 | The doc says what they show. |
| A4 | The reason for leaving out the rest of the Edit-deny harness was wrong, and no probe had a linked target, though the image links the hooks folder. | Fact-check | Incorrect (doc) | Fact-check claim 6 | for-author | — | ✅ Fixed in 82b858c8 | The hooks folder is a link in `shipped-*`; the doc names the rest as not probed. |
| A5 | An error in the guard read as MOVED, exit 1, instead of not run. | Fact-check + Architecture | Mostly accurate / Minor | Fact-check claim 7, architecture 3 | for-author | — | ✅ Fixed in 82b858c8 | — |
| A6 | Loose wording: the causes of a lasting `scratch-folder` gap, the comment on the web-taint file, the `//` form, the order of the additions. | Fact-check | Mostly accurate | Fact-check claims 8 to 11 | for-author | — | ✅ Fixed in 82b858c8 | — |
| A7 | A leaked fake API made the tests hang instead of fail. | Fact-check | Mostly accurate | Fact-check claim 12 | for-author | — | ✅ Fixed in 82b858c8 | It no longer holds the output. |
| A8 | Extra arguments were ignored, so `--record --help` replaced the stored results. | API consistency | Inconsistent | api-consistency 1 | for-author | — | ✅ Fixed in 82b858c8 | — |
| A9 | `--record` stored a weakened guard as the new normal without a word. | Security + Tech debt + API | Medium | security 1, tech-debt D2, api-consistency 6 | for-author | — | ✅ Fixed in 82b858c8 | It lists and counts what changes. |
| A10 | `match` does not cover the hook that marks a session after a web read, nor subagents, and nothing said so. | Security | Medium | security 2 | for-author | — | ✅ Fixed in 82b858c8 | Stated in the header and the doc. |
| A11 | The stored results did not say which probes, guard and rules they were measured with, so a change there was blamed on the version. | Architecture | Coupling | architecture 1 | for-author | — | ✅ Fixed in 82b858c8 | Two hashes on lines 2 and 3 of `expected.tsv`. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The verdict was one dense expression. | tech-debt D1 | Medium | for-author | — | ✅ Fixed in 82b858c8 (function `verdict`) |
| C2 | `-h` refused, bad argument not named; defaults of the limits, run time, "run from a checkout", live code in `runs/`, only the guard's hook group: not in the header. | api-consistency 2 to 4, performance 2, architecture 4 to 6 | Minor | for-author | — | ✅ Fixed in 82b858c8 |
| C3 | A broken `probes.json` was reported unlike `expected.tsv`. | api-consistency 5 | Minor | for-author | — | ✅ Fixed in 82b858c8 |
| C4 | The test file is tagged `fast` and takes over 20 s. | performance 1 | Low | for-author | — | ✅ Fixed in 82b858c8 (`slow`) |
| C5 | The scratch row can say AGREES because of a folder an older version left in a resumed session. | security 3 | Low | for-author | — | ✅ Fixed in 82b858c8 ("started, not resumed") |
| C6 | Reworded refusals turn many rows OTHER; recording them would lose the difference. `probes.json` was built by a script that is not kept. | tech-debt D3, D4 | Low | for-author | — | ✅ Fixed in 82b858c8 (both stated in the doc) |
| C7 | `reap()` gives up without a word after 100 rounds, about 5 s. | performance 3 | Informational | for-author | — | 🟢 Won't-Fix: never seen, the step takes under 0.2 s, and no verdict depends on it |
| C8 | The repo's coding rules list the live headless callers, and this script is not in the list. | api-consistency 7 | Minor | for-author | — | 🟢 Deferred: the file is outside the brief's paths; named in the ready marker |
| C9 | The fake API and driver are copies; the Python sits in a heredoc; every test records first; a scratch row that did not run holds back the answer. | tech-debt D5 to D8 | Low | for-author | — | 🟢 Won't-Fix: the brief sets the file name and place, the old copies are records, and a probe that did not run must not pass |
| C10 | Commit eb7baf91 says the doc's loose statements are corrected; some were left. | Fact-check claim 13 | Mostly accurate | for-author | — | 🟢 Won't-Fix: a commit message; the statements are corrected now |
| C11 | Three past runs with the real program have no stored output. | Fact-check claim 14 | Unverifiable | for-author | — | 🟢 Won't-Fix: the stub tests cover the same paths |

The brief's files are all that this self-merge branch may edit, so the declined rows above are the record in place of rows in the override log.

---

## ↩️ Considered Overrides

Scan: pre-filter, 273 of 1192 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A silent guard changes 12 rows of the run | ✅ Confirmed | Fact-check claim 16 (executed, all three runs) | Fact-check | for-orchestrator-synthesis |
| A probe that got no result never gives `match`, on the paths tried | ✅ Confirmed | Fact-check claim 18 (executed) | Fact-check | for-orchestrator-synthesis |

The critics' own positive claims were not run through a separate check in this pass, since the code changes after it; they are pending.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied. (Iteration 1 skipped them: loop-pass short-circuit, behavioral red confirmed.)

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/claude-version-reprobe.sh:150-165` | R2, R3, C1 | distinct defects: each states its own cause and fix |
| 2 | `scripts/claude-version-reprobe.sh:167-178` | A5, C5 | distinct defects: an error in the guard, and an old folder |
| 3 | `scripts/claude-version-reprobe.sh:189-239` | A1, A9, A11 | distinct defects: naming, recording, and inputs of the stored results |
