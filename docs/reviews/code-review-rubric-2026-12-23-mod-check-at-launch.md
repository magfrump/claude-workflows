Commit: a364e5dd
Fact-check runs: 1

# Code Review Rubric

**Scope:** main...HEAD on feat/mod-check-at-launch (pass 1, a loop pass, at a364e5dd) | **Reviewed:** 2026-12-23 | **Status: 🟢 PASS-1 FINDINGS FIXED** — the final confirming pass is still to run

Reports: code-fact-check-report, security-review, performance-review and api-consistency-review, each `-2026-12-23-mod-check-at-launch.md`.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `devcontainer-config/cc-isolated.sh:131`: the receipt was written from the manifest as it stood after the check, so a re-bless in another terminal during the run marked a config no container ran as verified | Security | Medium | Security 1 (reproduced) | for-author | — | ✅ Fixed | c0831b45: writes the probed hash; a test re-blesses during the check |
| A2 | `guides/devcontainer-setup.md:406`: the exit 2 row blamed only the Dockerfile line; the launcher calls the script too | Docs | Stale | Fact-check claim 22 | for-author | — | ✅ Fixed | c0831b45 |
| A3 | `scripts/cc-mod-check.sh:11`: "WHERE THIS RUNS" names only the image build | Docs | Stale | Fact-check claim 25 | for-author | — | Deferred | The brief puts this file out of scope. Listed for the dev cycle in the research doc. Revisit when the script is next edited |
| A4 | `test/cc-isolated-functions.bats:7`: the header said probe_boundary and main are only exercised by hand | Tests | Stale (before this branch) | Fact-check claim 26 | for-author | — | ✅ Fixed | c0831b45 |
| A5 | `devcontainer-config/cc-isolated.sh:112,119,332`: "self-probe" where the receipt also needs the mod check | Docs | Mostly accurate; API Minor | Fact-check claim 3, API 2 | for-author | — | ✅ Fixed | c0831b45, and the success line names both |
| A6 | Research doc: three statements slightly too broad | Docs | Mostly accurate, loop record | Fact-check claims 33, 34b, 35 | for-author | — | ✅ Fixed | c0831b45 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A timed-out check was told to recreate first, where a second launch is the cheap fix | Performance 1 | Low | for-author | L880 | ✅ Fixed c0831b45: the script's own way forward comes first |
| C2 | The announced 65 seconds is wrong when the limit is raised | Performance 2 | Informational | for-author | — | ✅ Fixed c0831b45 |
| C3 | The guide's exit table had no row for 126, 127 or another status | API 1 | Minor | for-author | — | ✅ Fixed c0831b45; "at launch only" was then wrong for `--probe-only` (drift check) and is mended in the next commit |
| C4 | An unwritable receipt refused with only bash's own error | API 3 | Minor | for-author | — | ✅ Fixed c0831b45, tested |
| C5 | "(exit 3)" reads as the launcher's own exit 3 | API 4 | Minor | for-author | — | ✅ Fixed c0831b45 |
| C6 | An earlier receipt stays after a refusal, so `--list` still says "verified live: yes" | Security 2, fact-check escalation | Informational | for-orchestrator-synthesis | — | Acknowledged: the config did pass, and no launch skips the check |
| C7 | The recreate ends any other session in the container, and the message did not say so | Security, goal-alignment note | Informational | for-author | — | ✅ Fixed c0831b45 |
| C8 | Four behaviours need a real container: what a recreate restores, DISABLE_AUTOUPDATER, the CLI's 126/127, and containerEnv reaching the script | Fact-check claims 8, 9, 10, 23 | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: a wrong guess still refuses; the host run is owed |

---

## ↩️ Considered Overrides

Scan: pre-filter, 100 of 1114 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/rebuild-hint-recreate` / 2026-10-15 | The hint's `--probe-only` step repeats a recreate when the build is the cause | 🟢 → Defer | Pre-existing, still a safe retry | Still holds. A Claude Code that updates itself again is the like case here; the refusal prints the edit that stops the updates. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| With a stubbed CLI, statuses 1, 3, 4, 126 and 127 make the launcher exit 1, write no receipt, start no session and not re-run the firewall | ✅ Confirmed | `devcontainer-config/cc-isolated.sh:744-770` at a364e5dd; FC claims 6, 21, 29 (executed) | Fact-check, security | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

None.
