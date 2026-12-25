Commit: 1f45a2ba
Fact-check runs: 1

# Code Review Rubric

**Scope:** `feat/guard-refuse-by-mode`, full branch against main | **Reviewed:** 2026-12-24 | **Status: 🟡 pass 1 done, its findings fixed, confirming pass to come**

Pass 1 (`--loop-pass`, full branch at 1f45a2ba, 1 fact-check run, all three core critics, tech-debt triage): 0 red, 8 amber, 10 green. Nothing is about what the guard lets through: the fact-check compared 660 payloads in each of the five listed modes and found no different answer, and the security critic ran 2,688 payloads through both guards and found none with a weaker answer.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The header named `SUBAGENT_BASH`, which this branch renamed `BASH_DENY` | Documentation | Stale | Fact-check 21 | for-author | — | ✅ Fixed | — |
| A2 | The research doc's steps for taking `auto` and `plan` off the list were incomplete: one test case named `auto` outside the lists, and three texts were not named. Convergence: fact-check + tech debt | Documentation, tests | Mostly Accurate | Fact-check 13b; tech-debt-triage TD4 | for-author | — | ✅ Fixed | The case uses `default`; the steps name every text. |
| A3 | `guides/bare-host-hook-wiring.md`: "the same call gives deny" came after the command that clears the mark, when the guard says nothing | Documentation | Mostly Accurate | Fact-check 15b | for-author | — | ✅ Fixed | — |
| A4 | `guides/sandbox-tool-map.md`: Bash on a settings file is refused in every mode, and the subagent row sent a real change to Edit or Write with no word on the mode. Convergence: fact-check + security | Documentation | Mostly Accurate; Informational | Fact-check 18a, 19; security-reviewer 2 | for-author | — | ✅ Fixed | — |
| A5 | The header left out that the ask held for an instruction file below `.claude/worktrees/`, and gave the study as the source for `manual`, which it does not mention | Documentation | Mostly Accurate; Unverifiable | Fact-check 22a, 8 | for-author | — | ✅ Fixed | `manual` was run again; the output is in `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`. |
| A6 | The hard Bash refusal's advice off the list was wrong for a session whose mark cannot be read: Edit and Write are refused there too | Text | Mostly Accurate | Fact-check 26 | for-author | — | ✅ Fixed | It says what to do when the tool refuses. |
| A7 | Loose statements: "the same answer in every mode" for hard files, where one text differs; which test payloads name a mode; a "checkout" that is a plain folder | Documentation, tests | Mostly Accurate | Fact-check 2, 28, 30 | for-author | — | ✅ Fixed | — |
| A8 | Commit 1320fe61 says "Size: 378 code lines"; the command gives 390 | Documentation | Mostly Accurate | Fact-check 32 | for-author | — | Accepted-immutable | A commit message cannot be edited. Both numbers are under the 400 limit. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | When the call names no mode, or a release renames `default`, the refusal's way on may not work, and nothing pointed to the guard's list | api-consistency-reviewer 1 | Minor | for-author | — | ✅ Fixed (one sentence in `NO_ASK_END`) |
| C2 | Three short descriptions left out the case where no mode is named | api-consistency-reviewer 2 | Informational | for-author | — | ✅ Fixed |
| C3 | The new file-tool refusal carries the file name uncleaned, beside a mode that is cleaned | security-reviewer 1 | Informational | for-author | — | Won't-Fix (override-log row; the reader wrote the path, and the older texts do the same) |
| C4 | The live check had no saved output | Fact-check 7; security-reviewer | Unverifiable | for-author | — | ✅ Fixed (run again on the changed guard, saved in `runs/guard-refuse-by-mode-2026-12-24/`) |
| C5 | The new tests ran every mode with every file, though the rule reads the mode alone | performance-reviewer 1 | Informational | for-author | — | ✅ Fixed (every mode with one file and command, every file with one mode) |
| C6 | `soft_gate` built a sentence that is false for one of its three branches, unused there | tech-debt-triage TD1 | Low (advisory) | for-author | 2026-12-23 `subagent_bash` flag row: its trigger is met | ✅ Fixed (branches reordered) |
| C7 | The slotted Bash text, and its overlap with the hard refusal | tech-debt-triage TD2 | Low (advisory) | for-orchestrator-synthesis | 2026-12-23 repeated-advice row: its trigger is met in effect | Won't-Fix (override-log row with a new trigger) |
| C8 | A renamed mode needs hand edits, in up to two places in the guard | tech-debt-triage TD3 | Low (advisory) | for-author | — | ✅ Fixed (a comment at `ASK_MODES` says so) |
| C9 | Four guard test files repeat the same harness | tech-debt-triage TD5 | Medium (advisory) | for-orchestrator-synthesis | 2026-12-23 repeated-setup row: its trigger is met | Deferred (override-log row; the research doc asks the dev cycle for its own unit) |
| C10 | One guide paragraph and two long source lines | Fact-check, tech-debt-triage TD2 | Low | for-author | — | ✅ Fixed (one of the two lines; the other is older text that must stay as it is) |

---

## ↩️ Considered Overrides

Scan: pre-filter, 139 of 1175 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/loops-stuck-on-approval` / 2026-12-23 | `soft_gate`'s `subagent_bash` flag leaves `what` and `review` unused | 🟢 → Defer | "a second caller needs the refusal" | Trigger met; see C6 |
| `fix/loops-stuck-on-approval` / 2026-12-23 | The subagent and hard Bash refusals repeat advice | 🟢 → Won't-Fix | "a third Bash refusal text" | Trigger met in effect; see C7 |
| `fix/loops-stuck-on-approval` / 2026-12-23 | Test setup repeated between guard test files | 🟢 → Defer | "a third guard test file" | Trigger met; see C9 |
| `answers-2026-09-20`, `fix/guard-redirect-no-space` | Shell writes the guard does not see (`TODO(N2)`, `TODO(A8)`) | 🟡 → Defer | Older than the branch | Inherited: not re-flagged, listed in the pre-mortem |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The 660 payloads tried give the same output from both guards in each of the five listed modes | ✅ Confirmed | `hooks/guard-trusted-writes.py` — "can_ask = mode in ASK_MODES"; FC claim 23 (executed); run again on the changed guard, 0 different | Fact-check | for-orchestrator-synthesis |
| Eight of the eleven new cases fail on the old guard | ✅ Confirmed | FC claim 9 (executed) | Fact-check | for-orchestrator-synthesis |
| 17 odd mode values each give a refusal and exit 0 | ✅ Confirmed | FC claim 10 (executed) | Fact-check | for-orchestrator-synthesis |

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
| 1 | `hooks/guard-trusted-writes.py`, `NO_ASK_END` and `soft_gate` | C1, C6, C8 | Not composed: a renamed mode gives refusals whose text now names the list; no unasked write follows |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
