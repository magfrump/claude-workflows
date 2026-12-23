Commit: c819b753
Fact-check runs: 1

# Code Review Rubric

**Scope:** main...HEAD on feat/cc-mod-check (full branch, loop pass 1) | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Reports: code-fact-check-report, security-review, performance-review, api-consistency-review and tech-debt-triage-review, each `-2026-12-22-feat-cc-mod-check.md`.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `test/scripts/cc-mod-check.bats:407`: the comment says a second copy of a Dockerfile step fails the test; it passed, even one writing the dead short id | Tests | Incorrect (high), test comment | Fact-check claim 30, tech-debt D1 | for-author | — | ✅ Fixed | a297e7fe; a second copy of each of the five steps now fails (run) |
| A2 | `guides/devcontainer-setup.md:400`: the exit 4 row says the control may still hold, but `admitted, did not run` means a mod got in | Docs | Mostly accurate; security Low | Fact-check claim 18b, security 1, tech-debt D2, API F2 | for-author | — | ✅ Fixed | a297e7fe |
| A3 | `guides/devcontainer-setup.md:484`: the egress profile and config hash are no longer the last layer | Docs | Stale | Fact-check claim 21 | for-author | — | ✅ Fixed | a297e7fe |
| A4 | `devcontainer-config/Dockerfile:551`: built-in mods still load; the comment says every unmanaged mod is refused | Docs | Mostly accurate | Fact-check claim 3 | for-author | — | ✅ Fixed | a297e7fe |
| A5 | `guides/devcontainer-setup.md:389`: an old container can still start when the build fails; what does not start is a session | Docs | Mostly accurate | Fact-check claim 17 | for-author | — | ✅ Fixed | a297e7fe |
| A6 | `test/scripts/cc-mod-check.bats:5`: the stub's PATH also held tools the script does not use | Tests | Mostly accurate | Fact-check claim 28 | for-author | — | ✅ Fixed | a297e7fe |
| A7 | `scripts/cc-mod-check.sh:94,133`: claude's stderr was printed raw, so a line of it could look like the script's own success line | API consistency | Inconsistent | API F1 | for-author | — | ✅ Fixed | a297e7fe: one line, control bytes replaced, tested. Bash's own "Killed" line stays; hiding it also hid the interrupt message |
| A8 | `devcontainer-config/Dockerfile:19`: the guide's version hold changes an argument above every heavy layer, so it rebuilds them all | Performance | Medium | Performance 1, tech-debt D3 | for-author | — | ✅ Fixed | a297e7fe: the guide says so. Moving the argument costs one full rebuild; noted for the dev cycle |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Guide exit 2 row and the exit 3 `--control` recovery were incomplete | API F2 | Minor | for-author | — | ✅ Fixed a297e7fe |
| C2 | `CLAUDE_CODE_REFRESH` lives only in the Dockerfile; a value in devcontainer.json would override it | API F3 | Minor | for-author | — | ✅ Fixed a297e7fe (comment) |
| C3 | The timeout variable and its extra 5 seconds were not in the guide or header | API F4 | Informational | for-author | — | ✅ Fixed a297e7fe |
| C4 | `# usage:` against the siblings' `# Usage:` | API F5 | Informational | for-author | — | ✅ Fixed a297e7fe |
| C5 | A refresh re-runs the elan layer, small only while `LEAN_TOOLCHAINS` is empty | Performance 2 | Low | for-author | — | ✅ Fixed a297e7fe (wording) |
| C6 | The check repeats per project per bless, about a second each | Performance 3 | Informational | for-orchestrator-synthesis | — | Acknowledged: accepted in the design |
| C7 | The verdict lapses when Claude Code updates itself after the build | Security 2 | Informational | for-orchestrator-synthesis | — | Split: unit 2 of the design (the launch check) |
| C8 | `--plugin-url`, synced plugins, dev-mods and a logged-in session are not exercised | Security 3 | Informational | for-orchestrator-synthesis | — | Acknowledged: watch Q-494 needs a logged-in observation |
| C9 | The script is on neither gate list | Tech-debt D4 | Advisory | for-orchestrator-synthesis | — | Split: listed for the dev cycle in the research doc |
| C10 | The verdict depends on debug-log wording | Tech-debt D5 | Advisory | for-orchestrator-synthesis | — | Acknowledged: fails as exit 4, guide says where to fix it |
| C11 | Commit c819b753 says the sketch changed in eight places; there are a few smaller ones | Fact-check claim 1 | Mostly accurate, loop record | for-author | — | ✅ Fixed a297e7fe in the research doc |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/doc-drift-cycle1` / 2026-10-15 | No documented way to refresh the image's cached Claude Code layer (security 2) | 🟢 → Defer | A refresh path was out of scope | Resolved by this branch: the refresh argument and its guide section. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Of the spellings tried, only the long id in the file keeps the four planted mods out on 2.1.356 (stand-in directory) | ✅ Confirmed | `devcontainer-config/Dockerfile:565` — "cc-plugin-sec-default@builtin"; FC claim 4 (executed) | Fact-check | for-orchestrator-synthesis |
| The logged-out check tried no connection to any address | ✅ Confirmed | `scripts/cc-mod-check.sh:89` — "env -i PATH"; FC claim 24 (executed) | Fact-check | for-orchestrator-synthesis |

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
| 1 | `guides/devcontainer-setup.md:389-412` | A2, A5, C1, C3 | distinct defects: each states its own fix |
| 2 | `devcontainer-config/Dockerfile:410-418` | A8, C2, C5 | distinct defects: each states its own fix |
| 3 | `test/scripts/cc-mod-check.bats:399-433` | A1 (claim 30, D1) | distinct defects: one defect, already stated whole |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
