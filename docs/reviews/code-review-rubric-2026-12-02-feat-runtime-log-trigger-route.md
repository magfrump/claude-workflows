Commit: aa43fe31
Fact-check runs: 1
# Code Review Rubric

**Scope:** feat/runtime-log-trigger-route, full branch `de858aa0...aa43fe31` (pass 1, --loop-pass) | **Reviewed:** 2026-12-02 | **Status: 🟡 PASSES WITH CONDITIONS** — 0 red, 8 amber open

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `trig \| grep -qF` under pipefail: grep's early exit SIGPIPEs trig past ~4 KB and the evidence block silently vanishes, no "NOT read" line (`scripts/dev-cycle.sh:334`) | Correctness / H2 | Low (executed, 5-38% miss at 4-64 KB) | Security F1 + Performance F2 + fact-check escalation 3 | for-author | — | Fixed | review round 1: see research doc's Review round 1 |
| A2 | Pin names compared case-sensitively; a mixed-case `host-record` name turns a trigger (`unpinned`) into `no-pin`; an all-upper name is dropped by `/[a-z]/` (`scripts/lib/runtime-log.sh:65-67,82`) | Correctness | Low (executed) | Security F2 + fact-check escalation 1 | for-author | — | Fixed | review round 1: see research doc's Review round 1 |
| A3 | `sort \| head -n 30` sorts by class name, so `unpinned` pairs (the trigger's own evidence) are cut first past 30 pairs (`scripts/lib/runtime-log.sh:91-93`) | Legibility | Medium | Performance F1 | for-author | — | Fixed | review round 1: see research doc's Review round 1 |
| A4 | The log path is a literal copy in `dev-cycle.sh:334` beside `RT_LOG`; drift makes the section vanish silently; the lib is loaded per record with a third copy of the guard | Coupling / S3 | High (Coupling) | Architecture F1, F3 + API escalation 2 | for-author | — | Fixed | review round 1: see research doc's Review round 1 |
| A5 | The lib parses two writer-owned formats with no contract note or test tying them; a renamed FAIL token reads as zero FAIL lines | Coupling / H2 | High (Coupling) | Architecture F2 | for-author | — | Fixed | review round 1: see research doc's Review round 1 |
| A6 | Skill says unclassified lines "are the cycle's to weigh"; the digest says "cannot tell" (`skills/dev-cycle/SKILL.md:623`, `runtime-log.sh:90`) | API consistency | Inconsistent | API A1 | for-author | — | Fixed | review round 1: see research doc's Review round 1 |
| A7 | Refusal prints plain `Not readable:`; the digest's convention (and this branch's own lib-missing line) is bold `**... NOT read** —` (`runtime-log.sh:52`) | API consistency | Inconsistent | API A2 | for-author | — | Fixed | review round 1: see research doc's Review round 1 |
| A8 | Research doc says the lib is 98 lines (95); "tested for both files" holds for the missing case only; comments overclaim (written by root; bold "when either is set"; "a swap ... is seen") | Documentation | Incorrect / Mostly accurate | Fact-check claims (doc-only, 🟡 under tier policy T) + API A4 | for-author | — | Fixed | review round 1: see research doc's Review round 1 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Whole log held ~3x in bash memory, linear in proxy uptime; stream awk from the checked fd | Performance F3 | Low | for-author | — | Fixed |
| C2 | Pins passed through one env string; E2BIG above 128 KiB aborts the digest | Performance F4 + Security info | Informational | for-author | — | Fixed |
| C3 | Skill step 2 omits the NOT-read line, three refusal reasons and `address-unknown`; header omits unclassified and lib-missing lines; lib-missing message omits the symlink case | API A3, A5 + fact-check | Minor | for-author | — | Fixed |
| C4 | `dev-cycle.sh` grows 784 → 797 lines (S8 drift, not breach) | Architecture F4 | Minor | for-author | — | Won't-Fix |
| C5 | A registry in the style of `lib/migrations.sh` if a second runtime trigger arrives | Architecture F5 | Informational | for-orchestrator-synthesis | — | Deferred |
| C6 | Section 8 "no input was skipped" can print while both runtime files were refused | API A6 | Informational | for-author | — | Won't-Fix |
| C7 | An unreadable parent directory reports "missing" rather than "cannot be opened" (still fails closed) | Security info | Informational | for-author | — | Fixed |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

## ⏭️ Skipped Core Critics

None: security, performance and api-consistency ran; architecture-review auto-selected (new module).

## 🧩 Composition check

- `scripts/dev-cycle.sh:332-341` (A1, A4; security, performance, architecture, fact-check): distinct defects — A1 is the pipe's exit status, A4 the duplicated literal; one rewrite of the line fixes both but neither states the other.
- `scripts/lib/runtime-log.sh:65-85` (A2, A5; security, architecture): composed → A5 already names A2 as its instance (writer-format drift); no new row.
