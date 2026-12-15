Commit: 7b23b8c0
Fact-check runs: 1
# Code Review Rubric

**Scope:** `research/permission-premises-retest`, full branch against main (`git diff main...HEAD`), loop pass 1 | **Reviewed:** 2026-12-15 | **Status: 🟡 PASSES WITH ITEMS** — 0 red; 2 amber, both fixed in the follow-up commit pending re-review

---

## 🔴 Must Fix

No red items. The fact-check (k=1, loop pass) returned 0 Incorrect claims, and no critic finding mapped to red.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The P4b residual, where the auto-approve hook approves from project allow rules that Claude Code ignores in an untrusted workspace, was routed only through owner option [1]. It needs its own narrowing item. (`docs/working/research-2026-12-15-permission-premises-retest.md`, "For the dev cycle") | Security | Medium | security-reviewer | for-author | — | Fixed | "For the dev cycle" now lists P4a and P4b as agent work that proceeds whatever the owner answers; proposal item 3 says the same. |
| A2 | The question about shrinking the guard's file-tool HARD tier rested on a Write-only probe of a literal path. `..` spellings, Edit, MultiEdit and NotebookEdit were untested. (research doc, second owner question) | Security | Medium | security-reviewer | for-author | — | Fixed | New probe P7: `..`, `.` and `//` spellings for Write and Edit are DENIED natively, before the hook runs, with or without a hook `ask`. MultiEdit is absent from 2.1.347's tool set. NotebookEdit was not settled, and symlinks and the TUI are untested. The question now names these untested cases and says to probe them before dropping the guard's `..` deny. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The "Obsolete" verdict, the suggestion to close the roadmap item and the guide sentence leave out the headless, Bash-and-Write scope | security-reviewer | Low | for-author | — | Fixed: the summary row and file-line table say "in a headless run", the roadmap item becomes a watch, and the guide sentence names a headless run with Bash, Write and Edit |
| C2 | The appendix harness interpolates paths into sed, JSON and a hook command that a shell re-parses | security-reviewer | Low | for-author | — | Fixed: hook commands read `$QPP_H`/`$QPP_W` from the environment, templates are copied without sed, and `run-probe.sh` refuses paths outside `[A-Za-z0-9_./-]` |
| C3 | The harness assumes `CLAUDE_CODE_SHELL` is honoured and has no trap cleanup | security-reviewer | Informational | for-author | — | Fixed: P0 stub-shell canary aborts `run-all.sh`; an EXIT trap stops the fake API and removes the temp dir |
| C4 | The appendix harness cannot be re-run from the doc, because the input files are missing and paths are hardcoded to the scratchpad | tech-debt-triage | Medium (advisory) | for-author | — | Fixed: all 37 input files are listed in Appendix A; the recorder uses `QPP_W` and its own directory |
| C5 | Harness cruft: a double `import os`, and the project template was not substituted | tech-debt-triage | Low | for-author | — | Fixed |
| C6 | Citations into hook files will go stale as follow-ups edit them | tech-debt-triage | Low | for-author | — | Won't-Fix: the `Last verified` and `Relevant paths` fields and the quoted section names locate them |
| C7 | The stale #39344 premise in about 8 enforcement, test and roadmap files | tech-debt-triage | Medium (advisory, pre-existing) | for-author | — | Deferred: proposal item 1 (enforcement files are out of this brief's scope) |
| C8 | Run time said "two minutes"; it is about 15 s | fact-check (Mostly accurate) | Low | for-author | — | Fixed |
| C9 | Q-176's hook was called "always-allow"; it approved only its nine strings | fact-check (Mostly accurate) | Low | for-author | — | Fixed |
| C10 | `bats test/foo.bats` was listed as "three groups"; it is two | fact-check (Mostly accurate) | Low | for-author | — | Fixed |
| C11 | The 26 SILENT/RAN rows were categorised as "no matching allow rule"; g07 and g15 have one | fact-check (Mostly accurate) | Low | for-author | — | Fixed |
| C12 | The guard premise was cited at `:15-18`; it is at `:16-18` | fact-check (Mostly accurate) | Low | for-author | — | Fixed |
| C13 | Guide: "a hook ask once overrode deny" rests only on upstream #39344 | fact-check (Unverifiable) | Low | for-author | — | Fixed: now attributed to the issue's report |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `integrate/q077-q078-q080` / 2026-09-27 (override-log row at line 147) | The hook re-implements part of Claude Code's permission engine; justified only if a hook `allow` overrides deny (#39344 shows it for `ask`) | See log | Prior call on the hook's deny reader | Context only. This diff changes no hook; the doc's P1 and P2 data bear on that call and are routed to the owner, not acted on. |

---

## ✅ Confirmed Good

No Confirmed-Good rows on a loop pass. The security critic's routed endorsement claims are pending execution verification until the terminal pass runs Stage 2.5.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Copy-only diff: no logic, query, loop or dependency change ships | `git diff --stat main...HEAD`: only `docs/working/research-…md` and `guides/bare-host-hook-wiring.md`; the appendix code is not installed or run by anything |
| api-consistency-reviewer | No public surface touched | No exported symbol, schema, CLI flag or config key changed |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | research doc, "For the dev cycle" and proposal items 3–4 | security F1, F2, F3; tech-debt 3 | distinct defects: each names a separate routing or scope gap, each with its own fix |
| 2 | research doc, Appendix A `run-probe.sh` | security F4, F5; tech-debt 1, 4 | distinct defects: interpolation, cleanup, reproducibility and cruft are separate fixes |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
