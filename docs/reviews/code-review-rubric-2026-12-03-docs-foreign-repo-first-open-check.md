Commit: 1175b42e
Fact-check runs: 1, 1
# Code Review Rubric

**Scope:** docs/foreign-repo-first-open-check, d7eaf13d..1175b42e (pass 2, `--loop-pass`, loop-pass default range from this rubric's pass-1 stamp; partial scope, earlier commits labelled context only) | **Reviewed:** 2026-12-03 | **Status: 🟡 NEEDS ATTENTION AT THE REVIEWED COMMIT** — no red; four Medium and one Incorrect, fixed in the commit after the pass; single-sample review; absence of findings is not an attestation

Delivery mode: self-read (one prose file). Fact-check k=1 (loop pass, decision 031). The fact-check and critic reports were returned in-session, not committed (this brief's Paths: none lands only its research doc and this rubric).

Pass 1 (at d7eaf13d) found one red (R1: the check covered only the launch tree) and fifteen amber or green rows; pass 2 re-checked every "Fixed after pass 1" row. They hold, except where a pass-2 row below names the residue: R1 holds conditionally (P2-A2, P2-A4), A4 partly (P2-A5, P2-A9), A9 mostly (P2-A3 to P2-A5), A2 was over-corrected into a new Incorrect (P2-A1). C2 stays Won't-Fix (unverified, the design does not depend on it).

---

## 🔴 Must Fix

None at 1175b42e.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| P2-A1 | Claude Code's trust prompts are documented to list hooks and helper commands (the `/cd` prompt, a `.mcp.json` headersHelper); "shows the permission rules, not the commands" is wrong (doc :16, :61, :65, :120) | Docs / Security | Incorrect; Low | fact-check C3; security-reviewer F5 | for-author | — | Fixed after pass 2 | — |
| P2-A2 | The headless marker fails open (flag added only when marked), and four `claude -p` calls bypass `claude_headless_flags()` (`self-improvement.sh:875,933,1923`, `si-morning-summary.sh:870`) | Security | Medium | security-reviewer F1; fact-check C24 | for-author | — | Fixed after pass 2 | — |
| P2-A3 | Code the design leaves running can append a user-level hook that `--setting-sources user` keeps loading; residual unstated | Security | Medium | security-reviewer F2 | for-author | — | Fixed after pass 2 (stated residual, with a cheap mitigation for the build) | — |
| P2-A4 | Subagent inheritance of the flag unverified but stated as fact; the probe's fallback to B reopens R1 for any surviving route | Security | Medium | security-reviewer F3; fact-check C21 (Unverifiable) | for-author | — | Fixed after pass 2 (probe extended; a surviving route stops the build) | — |
| P2-A5 | The digest misses code a digested script reaches indirectly, and fetching commands (`npx`, `uvx`) are undecided | Security | Medium | security-reviewer F4 | for-author | — | Fixed after pass 2 (fetching commands narrow; transitive code a stated residual) | — |
| P2-A6 | Six wordings: settings.md quote (C17); auditor class list (C19); `allowManagedHooksOnly` is managed-only, not `--settings` (C20, security F6); cite permissions.md on what the flag drops and narrow "unverified" (C23); `.gitmodules`/`.lfsconfig` had no print group (C25); "loses nothing" depends on `CLAUDE.md` loading (C28) | Docs | Mostly accurate | fact-check | for-author | — | Fixed after pass 2 | — |
| P2-A7 | §7 "All were fixed" omitted the Won't-Fix unverifiable | Docs | Mostly accurate | fact-check C30 | for-orchestrator-synthesis | — | Fixed after pass 2 | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| P2-C1 | S8's "does not grow `cc-isolated.sh` or `install.sh`" vs the unit growing both by a few lines | fact-check C31 | Low | for-author | — | Won't-Fix (the doc already says so at "What that makes it" and asks the brief to cap it) |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A default clone carries only sample hooks and a minimal `.git/config`; a tracked `*.md -diff` hides a change from plain `git diff` | ✅ Confirmed (pass 1) | executed probe, git 2.39.5 | fact-check pass 1 C14, C18 | for-orchestrator-synthesis |
| JSON-escaping before `scan_vis` removes the newline-forgery vector for settings values | ✅ Confirmed (read) | `cc-exit-scan.sh:1069-1071` | security-reviewer pass 2, endorsement | for-author |
| `scripts/lite-review.py` runs `claude -p` in an empty temp directory, so it loads no project | ✅ Confirmed (read) | `lite-review.py:168-178` | security-reviewer pass 2, primitive sweep | for-author |

---

## ⚠️ Unverified Findings

Security F1-F4 rest on read-static evidence and the docs as fetched. Product behaviour (what `--setting-sources user` drops, subagent inheritance) is deferred to the unit's host probe.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only with no logic changes | `git diff --stat d7eaf13d..HEAD` shows only `docs/` markdown |
| api-consistency-reviewer | No public API surface touched | no exported symbol, schema, flag or config key changed |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | research doc :16, :61, :65, :120 | FC C3, security F5 | one defect, two sources; merged as P2-A1 |
| 2 | research doc :79, :84, :90 | FC C21, C24; security F1, F3 | distinct defects: F1 is the marker and call sites, F3 the probe scope and fallback |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
