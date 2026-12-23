Commit: 14a8b906
Loop closed at 14a8b906
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** main...HEAD on feat/mod-check-at-launch (pass 1 at a364e5dd: rows A1-A6, C1-C8; final confirming pass at 14a8b906: rows A7-A13, C9-C12) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Reports: code-fact-check-report (merged from -r1, -r2, -r3), code-fact-check-submitted-claims, security-review, performance-review and api-consistency-review, each `-2026-12-23-mod-check-at-launch.md`. The files hold the final pass; claim and finding numbers in rows A1-A6 and C1-C8 are those of pass 1, whose reports are in commit 14a8b906.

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
| A7 | `test/cc-isolated-functions.bats:1345`: the section comment said a passing self-probe alone writes the receipt | Tests | Stale | Fact-check claim 25 | for-author | — | ✅ Fixed | 0c64cc84 |
| A8 | `devcontainer-config/cc-isolated.sh:756`: "a 'way forward' line above" exists only for exits 3 and 4 | Docs | Mostly accurate | Fact-check claim 8 | for-author | — | ✅ Fixed | 0c64cc84: conditional wording. On `admitted, did not run` the script's own line still suggests one retry, which is refused again |
| A9 | `devcontainer-config/cc-isolated.sh:119,748,1003`: "iff" too strong; a raised limit takes 5 s more; the NOTE put the mod check inside the self-probe | Docs | Mostly accurate | Fact-check claims 3, 6, 16 | for-author | — | ✅ Fixed | 0c64cc84 |
| A10 | `guides/devcontainer-setup.md:412`, `guides/cc-isolated-usage.md:1204`: 126 means "cannot run", not "lacks"; "let a mod in" also fits one exit 4 | Docs | Mostly accurate | Fact-check claims 13, 20 | for-author | — | ✅ Fixed | 0c64cc84 |
| A11 | `guides/cc-isolated-usage.md:1064`: "`--list` shows both" pointed at the wrong pair | Docs | Mostly accurate | Fact-check claim 19 | for-author | — | ✅ Fixed | 0c64cc84 |
| A12 | `test/cc-isolated-functions.bats:3556`: the name gave two cases, the body runs one | Tests | Mostly accurate | Fact-check claim 27 | for-author | — | ✅ Fixed | 0c64cc84: renamed; 127 is tested on a launch and shares the branch |
| A13 | `devcontainer-config/Dockerfile:496`, `devcontainer-config/cc-verify.sh:322`: comments leave out the mod check | Docs | Mostly accurate | Fact-check claim 43 | for-orchestrator-synthesis | — | Deferred | Outside this unit's paths; neither misleads. The Dockerfile one is listed for the dev cycle. Revisit when either file is next edited |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A timed-out check was told to recreate first, where a second launch is the cheap fix | Performance 1 | Low | for-author | L880 | ✅ Fixed c0831b45: the script's own way forward comes first |
| C2 | The announced 65 seconds is wrong when the limit is raised | Performance 2 | Informational | for-author | — | ✅ Fixed c0831b45 |
| C3 | The guide's exit table had no row for 126, 127 or another status | API 1 | Minor | for-author | — | ✅ Fixed c0831b45; "at launch only" was then wrong for `--probe-only` (drift check) and is mended in 14a8b906 |
| C4 | An unwritable receipt refused with only bash's own error | API 3 | Minor | for-author | — | ✅ Fixed c0831b45, tested |
| C5 | "(exit 3)" reads as the launcher's own exit 3 | API 4 | Minor | for-author | — | ✅ Fixed c0831b45 |
| C6 | An earlier receipt stays after a refusal, so `--list` still says "verified live: yes" | Security 2, fact-check escalation | Informational | for-orchestrator-synthesis | — | Acknowledged: the config did pass, and no launch skips the check |
| C7 | The recreate ends any other session in the container, and the message did not say so | Security, goal-alignment note | Informational | for-author | — | ✅ Fixed c0831b45 |
| C8 | Four behaviours need a real container: what a recreate restores, DISABLE_AUTOUPDATER, the CLI's 126/127, and containerEnv reaching the script | Fact-check claims 8, 9, 10, 23 | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: a wrong guess still refuses; the host run is owed |
| C9 | The guide's recovery steps left out the recreate that the launcher gives first | API 1 (final pass) | Minor | for-author | — | ✅ Fixed 0c64cc84 |
| C10 | The research doc's status line said "review next" | Fact-check claim 44 | Stale, loop record | for-author | — | ✅ Fixed 0c64cc84 |
| C11 | That the check adds under 5 seconds to a host launch is a guess | Submitted claim 4 | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: the script alone took 0.6 to 0.7 s here; the host run shows the rest |
| C12 | `test/install-host.bats`: a few tests can fail when run in parallel, two of them on main too | Fact-check r1, r3 notes | Informational | for-orchestrator-synthesis | — | Acknowledged: not this branch; reported to the dev cycle |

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
| With a stubbed CLI, every status from 1 to 255 makes the launcher exit 1 on both paths, with no receipt written and no session | ✅ Confirmed | `devcontainer-config/cc-isolated.sh:750` — "if [ \"$rc\" -eq 0 ]"; submitted claim 1 (executed) | Security, fact-check | for-orchestrator-synthesis |
| A mod refusal does not re-run the firewall script, also after a boundary retry that passed | ✅ Confirmed | `devcontainer-config/cc-isolated.sh:1050` — "finish_probe \"$ws\""; submitted claim 2 (executed) | Security, fact-check | for-orchestrator-synthesis |
| A re-bless during the check leaves the new config unverified, and an unwritable receipt refuses | ✅ Confirmed | `devcontainer-config/cc-isolated.sh:132` — "$CC_CONFIG_HASH"; submitted claim 3 (executed) | Security, fact-check | for-orchestrator-synthesis |

Not confirmed: how the real `devcontainer exec` passes a status on. If it turned a failure into 0, a launch would go ahead; the host run shows only a pass.

---

## ⚠️ Unverified Findings

None.

---

## ⏭️ Skipped Core Critics

None: security, performance and API consistency ran on both passes. No contextual critic matched.
