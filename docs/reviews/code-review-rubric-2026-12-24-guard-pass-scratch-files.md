Commit: 0c8fab13
Fact-check runs: 1

# Code Review Rubric

**Scope:** `feat/guard-pass-scratch-files`, full branch against main | **Reviewed:** 2026-12-24 | **Status: 🟡 CONDITIONAL PASS** — single-sample review; absence of findings is not an attestation

Pass 1 (`--loop-pass`, full branch at 0c8fab13, 1 fact-check run, all three core critics, tech-debt triage): 0 red, 9 amber, 9 green. No finding is about what the guard lets through: the security critic ran 1,981 generated paths through both guards, and every one whose ask went away was in the session's own folders and in no linked worktree. The ambers are all wording or labels.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `guides/sandbox-tool-map.md` said a policy-like name is fine in the scratchpad, while the guard's refusal forbids it; a command that then names the file can be refused again. The refusal's own reason ("anywhere else") was also too wide. Convergence: fact-check + API consistency | Documentation | Inconsistent; Mostly Accurate | api-consistency-reviewer 1 (executed); Fact-check 28 | for-author | — | ✅ Fixed | Both texts keep the name rule and give the same reason. |
| A2 | A test's title said "empty" for a session id no case sends | Documentation | Incorrect (test title) | Fact-check 34 | for-author | — | ✅ Fixed | An empty id gives no opinion on any soft path, on main too. |
| A3 | The pre-mortem said doubled slashes are refused; they are folded and judged as the same path | Documentation | Incorrect (doc only) | Fact-check 5; security-reviewer (confirmed, no bypass) | for-author | — | ✅ Fixed | — |
| A4 | The guard's docstring put the `CLAUDE_CODE_TMPDIR` part under "Measured"; it is inferred | Documentation | Mostly Accurate | Fact-check 30 | for-author | — | ✅ Fixed | — |
| A5 | The README and three guides gave different limits for the pass, and one read as if a single worktree brought every ask back. Convergence: fact-check + API consistency + tech debt | Documentation | Mostly Accurate; Minor | Fact-check 1, 23, 24; api-consistency-reviewer 4; tech-debt-triage 3 | for-author | — | ✅ Fixed | — |
| A6 | The guard's header still said, with no exception, that a subagent's file tools ask | Documentation | Minor | api-consistency-reviewer 2 | for-author | — | ✅ Fixed | — |
| A7 | In `guides/cc-isolated-usage.md` "That is a content-provenance control" pointed at the new exemption | Documentation | Minor | api-consistency-reviewer 3 | for-author | — | ✅ Fixed | — |
| A8 | Loose statements in the research doc, plan and pre-mortem: one record or one session that does not match the folder rule; Claude Code's own refusal in the live run; the list of uncovered families; "complete"; what a failing test prints | Documentation | Mostly Accurate | Fact-check 2, 3, 10, 12, 20 | for-author | — | ✅ Fixed | — |
| A9 | The research doc cited an earlier finding with no source | Documentation | Unverifiable | Fact-check 22 | for-author | — | ✅ Fixed | It names `research-2026-12-23-auto-approve-widening.md`, the table of modes. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A scratch folder that `CLAUDE_CODE_TMPDIR` puts inside a worktree passes | security-reviewer 1 | Informational | for-author | — | ✅ Fixed (stated in the header and the pre-mortem; the code stays) |
| C2 | "This session's own job" is whatever `CLAUDE_JOB_DIR` names; a session started from a job's shell may inherit it | security-reviewer 2 | Informational | for-author | — | ✅ Fixed (wording) |
| C3 | A skill installed as a link into scratch can be edited by its scratch path | security-reviewer 3 | Informational | for-author | — | ✅ Fixed (added to the pre-mortem's family 10) |
| C4 | The scratch check runs before the marker check, so an unmarked session pays 4 to 8 ms CPU on a soft write; `import hashlib` is most of it | performance-reviewer 1, 2 | Low | for-author | — | Won't-Fix (small beside a 60 ms hook and only on soft writes; the order keeps the change to one condition) |
| C5 | The folder walk grows faster than path depth; the longer source adds 0.8 ms to every call | performance-reviewer 3, 4 | Low; Informational | for-author | — | Won't-Fix (under 1 ms at real depths) |
| C6 | No test or watch notices when Claude Code moves the scratch folder | tech-debt-triage 1 | Medium (advisory) | for-orchestrator-synthesis | — | Deferred to the dev cycle (named in the research doc; this branch may not edit the watch list) |
| C7 | The current folder layout had no test at its default place, `/tmp` | tech-debt-triage 2 | Low | for-author | — | ✅ Fixed |
| C8 | The new suite started the guard 512 times. Convergence: API consistency + tech debt | api-consistency-reviewer 6; tech-debt-triage 4 | Low | for-author | — | ✅ Fixed (all tools and callers on both folders and on one ask in each; one Write elsewhere) |
| C9 | Two docstring notes: when the old layout can go, and why `_under_worktree` is not `_verified_worktree`. No case for the `path` input key | tech-debt-triage 5, 6; api-consistency-reviewer 5 | Low; Informational | for-author | — | ✅ Fixed (notes); the `path` case is Won't-Fix (that key is read before the new code) |

---

## ↩️ Considered Overrides

Scan: pre-filter, 126 of 1165 rows

No row matches a finding of this review.

---

## ⏭️ Skipped Core Critics

None. `tech-debt-triage` ran because the diff is over 500 lines with its working docs.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `hooks/guard-trusted-writes.py`, `_in_own_scratch` and `_under_worktree` | C1, C3, C5 | distinct: a stated limit, an accepted risk, a cost |
| 2 | `hooks/guard-trusted-writes.py`, `_scratch_roots` | A4, C2, C4, C6 | distinct: two labels, a cost, a missing signal; all fail towards asking |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
