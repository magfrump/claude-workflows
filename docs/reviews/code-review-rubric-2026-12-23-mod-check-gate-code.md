Commit: 68b55621
Loop closed at 68b55621
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** feat/mod-check-gate-code, `main...HEAD` | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — pass 3 found no red and no amber; every earlier amber is fixed

---

## 🔴 Must Fix

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The plan says tests pin the copies that had no pin; only "PATHS' nine" gained one (`docs/working/plan-2026-12-23-mod-check-gate-code.md:9`) | Docs | Incorrect (high), doc only | Fact-check 6; tech-debt D1 | for-author | — | ✅ Fixed | Reworded |
| A2 | The pre-mortem's bare "Yes" on "only one of the copies updated" is too wide | Docs | Mostly accurate | Fact-check 10; tech-debt D1 | for-author | — | ✅ Fixed | Names the two comments kept by hand |
| A3 | `README.md:162` lists three of the five host tools (older gap, on an edited line) | Docs | Mostly accurate | Fact-check 2; tech-debt D3 | for-author | — | ✅ Fixed | Two names added |
| A4 | Decision-log row 96 does not say that a comment-only change needs no trailer | Docs | Mostly accurate | Fact-check 5 | for-author | — | ✅ Fixed | — |
| A5 | Both guides leave out the comment-only exemption (older gap, on edited lines) | Docs | Mostly accurate | Fact-check 21 | for-author | — | ✅ Fixed | — |
| A6 | The research doc's gate-path list for this merge omits `scripts/build-loop.sh` | Docs | Mostly accurate | Fact-check 19 | for-author | — | ✅ Fixed | — |
| A7 | `README.md:162` does not say that a change to comments only passes without a trailer | Docs | Mostly accurate (3 of 3 replicates) | Pass 2 fact-check 3; api-consistency 2; tech-debt 1 | for-author | — | ✅ Fixed | Pass 1 fixed the same gap in the guides and row 96 only |
| A8 | "Not end-anchored, like `enforcement`" is loose now that two entries are anchored (`hooks/live-verify-gate.sh:125`) | Comments | Mostly accurate (1 of 3) | Pass 2 fact-check 39; api-consistency 3; tech-debt 2 | for-author | — | ✅ Fixed | "like most of" |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Research doc: "the only text there that names the probe" is true of step 6 only | Fact-check 16 (loop's own record) | Mostly accurate | for-author | — | ✅ Fixed |
| C2 | Research doc: the two scan files joined `GATE_CODE`, not the hook's list, in 6977b1a4 | Fact-check 18 (loop's own record) | Mostly accurate | for-author | — | ✅ Fixed |
| C3 | `skills/code-review/SKILL.md` mechanic 7 describes the enforcement set without the mod check | api-consistency 1 | Minor | for-author | — | ✅ Fixed |
| C4 | The setup guide's definition of enforcement files does not name the script | api-consistency 2 | Minor | for-author | — | ✅ Fixed |
| C5 | The guide's repair step for `judge()` does not say the commit needs a trailer | api-consistency 3 | Informational | for-author | — | ✅ Fixed |
| C6 | "The gate that runs differs" (`skills/dev-cycle/SKILL.md:307`) is loose when only the mod check changed | api-consistency 4 | Informational | for-author | — | Deferred (override log) |
| C7 | The gate-code list is copied by hand; the `build-loop.sh` header and the lib comment have no pin | api-consistency 5; tech-debt D2 | Informational | for-author | 2026-12-15 `feat/git-exec-state-answer-filter` Won't-Fix, its revisit trigger reached | Won't-Fix (override log, renewed) |
| C8 | The lines that call the mod check (`devcontainer-config/Dockerfile`, `devcontainer-config/cc-isolated.sh`) are not gate code | security 1; tech-debt D4 | Informational | for-author | — | Deferred (override log) |
| C9 | A shebang-only change reads as a comment to the hook (`hooks/live-verify-gate.sh:184`) | security 2 | Informational | for-author | — | Won't-Fix (override log) |
| C10 | The setup guide's unit-test step does not name the mod check's own suite (`guides/devcontainer-setup.md:351`) | Pass 2 api-consistency 1 | Minor | for-author | — | ✅ Fixed |
| C11 | Loop's own records: plan status, three pre-mortem sentences, one research sentence | Pass 2 fact-check 9, 14, 15, 17, 25 | Stale / Mostly accurate | for-author | — | ✅ Fixed |
| C12 | `hooks/wiring.json:32` uses the bare term "cc-isolated enforcement file" | Pass 2 api-consistency 4 | Informational | for-author | — | No change: it is true, and the critic recommends none |
| C13 | The list of what the hook gates is restated in four documents | Pass 2 tech-debt 1 | Medium carrying cost (advisory) | for-author | — | Deferred (override log) |
| C14 | Loop's own records: what `--control` catches, "names the probe", "no trailer" | Pass 3 fact-check 8, 11, 14 | Mostly accurate | for-author | — | ✅ Fixed after the last pass, unread by it |
| C15 | The hook's refusal text gives a kernel reason, which does not fit the mod check (`hooks/live-verify-gate.sh:232`) | Pass 3 api-consistency 1 | Informational | for-author | — | Deferred (override log) |
| C16 | The mod check's working directory holds a planted project, not an empty one (root `CLAUDE.md:10` lists it as a live caller) | Pass 3 api-consistency 2 | Informational | for-author | — | No change: planting is what it tests, and the critic recommends none |
| C17 | The enforcement set has a second hand-kept exception; a dated note in the setup guide; long comment lines | Pass 3 tech-debt 1-3 | Low (advisory) | for-author | — | Carried (override log) |

---

## ↩️ Considered Overrides

Scan: pre-filter, 553 of 1154 rows (pass 1: 547 of 1150)

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/git-exec-state-answer-filter` / 2026-12-15 | The gate-code list is kept by hand; "PATHS' eight" has no test | 🟢 → Won't-Fix | Older debt; revisit at the next gate-code file | Trigger reached. The prose count is now pinned; the rest is renewed as C7 |
| `feat/build-loop-u4c` / 2026-10-13 | The image-lag pathspec is case-sensitive | 🟢 → Won't-Fix | Scripts run by exact path | Inherited |
| `feat/build-loop-u3a3` / 2026-10-10 | `scripts/health-check.sh` is not gate code | 🟡 → Deferred | Routed | Not applicable: other paths are out of scope |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The skill's paste installs only when all twelve checks pass, and refuses when only the mod check changed (stub installer) | ✅ Confirmed | `skills/dev-cycle/SKILL.md:326` — `case "$n" in 12) ./devcontainer-config/install.sh`; pass 1 fact-check claims 11 and 27, pass 2 claim 45 (executed) | Fact-check | for-orchestrator-synthesis |
| No launch path in `cc-isolated.sh` starts Claude Code before the mod check has passed | ✅ Confirmed | `devcontainer-config/cc-isolated.sh:768` — `probe_mods "$@" \|\| return 1`; fact-check claims 25 and 26 (executed, stubbed CLI; all paths listed) | Fact-check | for-orchestrator-synthesis |
| The new hook, scan, floor and merge cases fail without the change | ✅ Confirmed | `test/hooks/live-verify-gate.bats:195`; fact-check claim 28 (executed, by mutation) | Fact-check | for-orchestrator-synthesis |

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
| 1 | `docs/working/plan-2026-12-23-mod-check-gate-code.md:9` | A1, D1 | distinct defects: both state the same one in full |
| 2 | `README.md:162` | A3, D3 | distinct defects: both state the same one in full |
| 3 | `scripts/build-loop.sh:572-577` | A1, C7 | distinct defects: a wrong sentence, and a copy left by hand |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.

Iteration scope: pass 1 full branch, one fact-check run; pass 2 full branch, three fact-check runs; pass 3, the last, full branch, three fact-check runs, clean. Row IDs C1-C9 and A1-A6 cite pass 1's fact-check numbers (its report is in git at 61321382). The fix-drift check on pass 1's fixes found one unclear sentence in the setup guide, fixed in f351b14c; the one on pass 2's fixes found one in the pre-mortem, fixed in 68b55621. Only C14's wording in the loop's working docs changed after pass 3.
