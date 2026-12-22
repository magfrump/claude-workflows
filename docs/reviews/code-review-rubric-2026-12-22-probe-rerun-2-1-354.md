Commit: 34b2a527
Fact-check runs: 1
# Code Review Rubric

**Scope:** research/probe-rerun-2-1-354, `main...HEAD`: pass 1 at 34b2a527 (full branch, `--loop-pass`, k=1) | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

`DOC` is `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`; `tools/`, `results/` and `expected/` are under `runs/probe-rerun-2-1-354-2026-12-22/`. Line numbers are those of the reviewed commit.

---

## 🔴 Must Fix

No red findings.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | DOC:44 "Two harness changes beyond the `BASE=` line" misses three | Docs | Incorrect (doc-only) | Fact-check claim 10 | for-author | — | ✅ Fixed | 180611e7 |
| A2 | DOC:61 row R9 says seven spellings DENIED; both runs show six | Docs | Incorrect (doc-only) | Fact-check claim 11b | for-author | — | ✅ Fixed | 180611e7 |
| A3 | `tools/rerun-retest.sh.txt:2` header omits P9 | Docs | Stale | Fact-check claim 29 | for-author | — | ✅ Fixed | 180611e7 |
| A4 | DOC:18, DOC:164 "closes the `${HOME}` spelling, and only that" could shrink the parallel narrowing: other variables, globs and `~user` were untested, and so was the absolute deny form | Security | Medium | security-reviewer 1 + fact-check claim 4 | for-author | — | ✅ Fixed | 180611e7: measured as P10 (140 new verdicts); conclusion widened |
| A5 | DOC:116 "a non-managed settings file cannot switch it off" was shown for one option in one source; turning off the policy plugin was untested | Security | Medium | security-reviewer 2 + fact-check claim 18a | for-author | — | ✅ Fixed | 180611e7: measured as F7 and F8 (neither switches it off); wording limited |
| A6 | DOC:168 recommends the newer plugin id, which an older release may ignore silently | Security | Medium | security-reviewer 3 | for-author | — | ✅ Fixed | 180611e7: short id recommended, with the check a shipped file needs |
| A7 | DOC:170 rules out `allowManagedHooksOnly` without the condition (managed guards) under which it is a candidate | Security | Medium | security-reviewer 4 | for-author | — | ✅ Fixed | 180611e7 |
| A8 | DOC:35, DOC:147: one version read inherits `CLAUDE_CONFIG_DIR`; `modgap-guard.py` sets no temp `HOME` | Docs | Mostly accurate | Fact-check claim 8 | for-author | — | ✅ Fixed | 180611e7 |
| A9 | DOC:122 misses citers (roadmap line 50's second clause, the narrowing brief's Motive, the original of the Q-474 paste) | Docs | Mostly accurate | Fact-check claim 20b | for-author | — | ✅ Fixed | 180611e7 |
| A10 | DOC:166 "opens every `Edit` deny" rests on one rule | Docs | Mostly accurate | Fact-check claim 24a | for-author | — | ✅ Fixed | 180611e7 |
| A11 | DOC:113, DOC:169: 2.1.328 is a first changelog mention, for embedding apps, not a proven minimum | Docs | Mostly accurate | Fact-check claim 25 + security-reviewer 5 | for-author | — | ✅ Fixed | 180611e7 |
| A12 | `tools/diff-verdicts.sh` exits 1, not 2, on a garbage expected file or no arguments | Docs | Mostly accurate | Fact-check claim 26 | for-author | — | ✅ Fixed | 180611e7: script fixed, six bad-input cases tried |
| A13 | DOC:173-176 the re-run recipe omits the scratch layout, what CRFAKE_DIR holds, and `modgap-guard.py` | Docs | Mostly accurate | Fact-check claim 27 | for-author | — | ✅ Fixed | 180611e7 |
| A14 | `tools/modgap-managed-flag.sh.txt:9-13` phase list omits six phases | Docs | Mostly accurate | Fact-check claim 30 | for-author | — | ✅ Fixed | 180611e7 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "No network" is asserted, not shown, for the logged-out probes | security-reviewer 6 | Low | for-author | — | Fixed (180611e7, wording) |
| C2 | Five claims had no stored evidence (second pass, `--help`, two `--settings`, timing, Q-490's basis) | Fact-check claims 9, 15b, 21, 22, 28 | Unverifiable | for-orchestrator-synthesis | — | Fixed (180611e7: `results/mod-gap/2f-cli-checks.txt`, `results/retest/second-pass.txt`, wording) |
| C3 | The expected file depends on this repo's hook as well as on Claude Code | tech-debt-triage 1 | Medium | for-author | — | Fixed (180611e7, doc note) |
| C4 | `compare-editdeny.sh` always exits 0 and ignores missing lines | tech-debt-triage 2 | Low | for-author | — | Fixed (180611e7) |
| C5 | DOC:173 says the re-run-script Idea is answered; it is only partly met | tech-debt-triage 3 | Medium | for-author | — | Fixed (180611e7) |
| C6 | Each run dir carries its own copy of the tools | tech-debt-triage 4 | Medium | for-author | — | Deferred (the roadmap Idea "Make a version re-probe a script, not a loop"; outside this brief's paths) |
| C7 | Mod-gap and `cr-*` outputs have no expected file | tech-debt-triage 5 | Medium | for-author | — | Deferred (same Idea; the recipe now says to compare by eye) |
| C8 | Duplicated mod scaffolding in the managed-flag probe | tech-debt-triage 6 | Low | for-author | — | Won't-Fix (one-off probe) |
| C9 | An expired outer `timeout` leaves the nested session running | performance-reviewer 1 | Low | for-author | — | Fixed (180611e7, re-run note; seen once during this loop) |
| C10 | No `timeout` has `-k` | performance-reviewer 2 | Low | for-author | — | Fixed (180611e7, re-run note) |
| C11 | No overall cap on the managed-flag probe; work dirs kept | performance-reviewer 3, 4 | Informational | for-author | — | Won't-Fix (one-off probes; scratch only) |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The 144 verdicts of P0-P8 are the same on 2.1.348 and 2.1.354 | ✅ Confirmed | `verdicts.py` run on both stored `run-all.txt` files, `diff` exit 0 (fact-check claim 2, executed) | Fact-check | for-orchestrator-synthesis |
| The Edit-deny output is the same on both versions, versions and temp paths masked | ✅ Confirmed | `results/edit-deny/compare-vs-2.1.348.txt:1` — "differ at full width: 0" (fact-check claim 13, executed) | Fact-check | for-orchestrator-synthesis |
| Every P9 cell in the doc's table matches the stored output | ✅ Confirmed | `matrix.py` output equals `p9-matrix.md.txt` (fact-check claim 3, executed) | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No consumer-facing surface: a research doc and stored probe files | `git diff --stat main...HEAD` shows only `docs/working/` and `runs/` |

test-strategy (contextual) was not selected: no source file changed.

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
