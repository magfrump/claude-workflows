Commit: 3dd981f9
Loop closed at 3dd981f9
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `feat/guard-pass-scratch-files`, full branch against main | **Reviewed:** 2026-12-24 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 (`--loop-pass`, full branch at 0c8fab13, 1 fact-check run, all three core critics, tech-debt triage): 0 red, 9 amber, 9 green. No finding is about what the guard lets through: the security critic ran 1,981 generated paths through both guards, and every one whose ask went away was in the session's own folders and in no linked worktree. The ambers are all wording or labels.

Pass 2 (confirming, full branch at 3dd981f9, 3 fact-check runs, all three core critics): 0 red, 5 new amber (A10 to A14), 6 new green. No direct Write outside the two folders, and none in a git worktree there, got a weaker answer. The security critic found one two-step route the pre-mortem had wrong (A10): a policy-named file written in scratch, then copied out by a command that does not name it.

**Outcome: the loop ends after 2 iterations by exit condition 3, "Last pass's findings fixed".** No review pass read the edits made after pass 2: the guard's header paragraph (its code is unchanged, compared by syntax tree), one line of the README, one guide bullet, a test title, and sentences in the research doc and pre-mortem. The guard's tests and the live run were repeated on the final version. The drift check after pass 2 had three low findings, all fixed: `TODO(N2)` did not cover a folder copy to a place other than the config dir, and two sentences of these review records.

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
| A10 | The pre-mortem called a copy out of scratch "Unchanged". A policy-named file written in scratch and then moved by `cp -r <scratch>/out/. <repo>/` met one ask before and meets none now | Security | Medium (floor rule) | Pass 2 security-reviewer F1 (executed) | for-author | — | ✅ Fixed (stated in the header, the pre-mortem, a guide and the research doc) | The code stays: main has an equal route (a plain diff, then `git apply`), the copy gap is the guard's `TODO(N2)`, and S1 accepts a relaxation that states its residual risk. |
| A11 | The research doc's "in that mode" pointed at `bypassPermissions`, where the job-folder write lands with either guard | Documentation | Incorrect (doc only) | Pass 2 fact-check cluster 1 | for-author | — | ✅ Fixed | — |
| A12 | The research doc still said every path is tried with all tools and callers | Documentation | Stale | Pass 2 fact-check cluster 2 (all three runs) | for-author | — | ✅ Fixed | — |
| A13 | Loose statements: "cannot be read" in the header; the README and one guide on links; "nothing else changed"; a leading `//`; the source of the threat model; "unset" in a test title | Documentation | Mostly Accurate | Pass 2 fact-check clusters 4 to 9 | for-author | — | ✅ Fixed | — |
| A14 | The refusal and the tool map say a command naming a path below a bare `skills`, `memories`, `commands` or `agents` folder can be refused; the Bash rule needs `.claude` before it. Commit 1ae34828 says the texts "give the same limits"; they agree, but not all list every limit | Documentation | Mostly Accurate | Pass 2 fact-check clusters 3, 10 | for-author | — | Won't-Fix | The advice errs on the safe side, and splitting the list makes it harder to follow (api-consistency-reviewer, pass 2). Revisit when the refusal text is next edited. The commit message stays: the branch may only add commits. |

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
| C10 | A scratch folder inside a worktree through the config dir, and a checkout with no `.git` (`--work-tree`), are not caught | Pass 2 security-reviewer F2, F3 | Informational | for-author | — | ✅ Fixed (stated in the header and the pre-mortem) |
| C11 | One header line was not re-wrapped | Pass 2 api-consistency-reviewer 1 | Minor | for-author | — | ✅ Fixed |
| C12 | No test pins the refusal's words about the scratchpad | Pass 2 api-consistency-reviewer 2 | Informational | for-author | — | Won't-Fix (the words are advice; the tests pin what an agent must not miss) |
| C13 | Soft writes pay 5 to 9 ms CPU for the check, in unmarked sessions too (C4 again, measured again) | Pass 2 performance-reviewer 1 | Low | for-author | — | Won't-Fix (as C4) |
| C14 | The folder walk's cost peaks at about 0.2 s, 1,900 folders deep | Pass 2 performance-reviewer 2 | Informational | for-orchestrator-synthesis | — | Won't-Fix (as C5) |
| C15 | The new test file takes 17 to 31 s on the loaded machine | Pass 2 performance-reviewer 3 | Informational | for-author | — | Won't-Fix (13 s here with 4 jobs, after C8's cut) |

---

## ↩️ Considered Overrides

Scan: pre-filter, 126 of 1165 rows

No row matches a finding of this review.

---

## ⏭️ Skipped Core Critics

None in either pass. `tech-debt-triage` ran in pass 1, because the diff is over 500 lines with its working docs. It was left out of pass 2: it is advisory, and pass 1's fixes changed no code in the hook, only its tests and texts.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `hooks/guard-trusted-writes.py`, `_in_own_scratch` and `_under_worktree` | C1, C3, C5 | distinct: a stated limit, an accepted risk, a cost |
| 3 | `hooks/guard-trusted-writes.py`, the header's "Scratch" paragraph | A10, A13, C10, C11 | distinct: three stated limits and two wording defects, fixed in one rewrite |
| 2 | `hooks/guard-trusted-writes.py`, `_scratch_roots` | A4, C2, C4, C6 | distinct: two labels, a cost, a missing signal; all fail towards asking |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
