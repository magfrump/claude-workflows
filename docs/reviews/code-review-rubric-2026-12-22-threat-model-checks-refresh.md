Commit: 2e3b14f8
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `main...HEAD` (research/threat-model-checks-refresh) | **Reviewed:** 2026-12-22 | **Status: 🟡 IN PROGRESS** — passes 1 and 2 of the loop, no red; pass 2's fixes await a third pass

Pass 1 (09132088, a loop pass) ran one fact-check (28 claims, 22 Verified), the security critic and the API-consistency critic. "Doc" is `docs/working/research-2026-12-22-threat-model-checks-refresh.md`; line numbers are those at the pass that found the row. The agents returned their reports as messages; this rubric holds their findings.

Pass 2 (2e3b14f8, full scope, without `--loop-pass`) ran three fact-checks (28 to 31 claims each; none Incorrect or Stale), then the same two critics: security 3 Medium, 3 Low, 1 Informational; API consistency 4 Minor, 4 Informational. Rows A14 to A25 and C7 to C13 are from it. While its fixes were made, a wider search found A25, which no reviewer had: a cycle record that reached main during the pass, which the doc's own command missed.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Doc:3 leaves the November doc's §5 script line and closing note in force; both repeat the wrong "bound changed" claim. It also does not say that R2's trigger changes | Accuracy + consistency | Incorrect (doc only) / Inconsistent | Fact-check 1, API 2 | for-author | — | 🟡 Fixed | Both named as replaced; a new script line given |
| A2 | Doc:183 says the guard refuses `2>&1`; it does not | Accuracy | Incorrect (doc only) | Fact-check 25a | for-author | — | 🟡 Fixed | Example dropped |
| A3 | Doc:28 "the one real change" overlooks in-place edits to the deny rules and the guard | Accuracy | Mostly accurate | Fact-check 4b | for-author | — | 🟡 Fixed | Reworded, with two commits |
| A4 | Doc:28 the listed searches do not give the two sandbox commits, and one returns two | Accuracy | Mostly accurate | Fact-check 5 | for-author | — | 🟡 Fixed | Command added; "take the older" |
| A5 | Doc:82 "never for a Bash write" is too strong | Accuracy | Mostly accurate | Fact-check 12b | for-author | — | 🟡 Fixed | Reworded |
| A6 | Doc:160 plan line 109 also names F21 | Accuracy | Mostly accurate | Fact-check 23 | for-author | — | 🟡 Fixed | Added |
| A7 | Doc:91 prints a token held in a `url.<address>.insteadOf` key name | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | Masked with `sed`; tried on a planted fake |
| A8 | Doc:86-98 reads good when the token is in the remote URL | Security | Medium | Security 2 | for-author | — | 🟡 Fixed | A count that prints no URL; tried on a planted fake. SSH agent and askpass variables added |
| A9 | Doc:100-107 drops the November doc's warning that a push by URL leaves no trace | Security | Medium | Security 3 | for-author | — | 🟡 Fixed | Limits line restored and widened |
| A10 | Doc:86-98 "the container holds nothing" is shown for one session, though `GH_TOKEN` is a launch option | Security | Medium | Security 4 | for-author | — | 🟡 Fixed | Bound limited to the session; a question for the owner added |
| A11 | Doc:39 shows neither the hook's matcher nor whether its script exists | Security | Medium | Security 5 | for-author | — | 🟡 Fixed | Matcher printed, `ls -l` added |
| A12 | Doc:127 contradicts the R8 row's trigger, which stays in force | Consistency | Inconsistent | API 1 | for-author | — | 🟡 Fixed | C8 now says how the two relate |
| A13 | Doc:60 cites Q-483 as the approval; the open entry is Q-487 | Consistency | Inconsistent | API 3 | for-author | — | 🟡 Fixed | Q-487 named, and what the warning does |
| A14 | Doc:3 does not name the November doc's §6 clause that calls the auto-approve hook R2's bound | Accuracy | Mostly accurate | Fact-check M1 (3/3) | for-author | — | 🟡 Fixed | Named as replaced |
| A15 | Doc:30 "the only mechanism added or removed" is too strong | Accuracy | Mostly accurate | Fact-check M2 (3/3) | for-author | — | 🟡 Fixed | Limited to the bound; the other changes named |
| A16 | Doc:46 gives one of row 88's two revisit conditions | Accuracy | Mostly accurate | Fact-check M3 (2/3) | for-author | — | 🟡 Fixed | Both given |
| A17 | Doc:87 leaves out the config audit hook and the wider trigger of the guard hook | Accuracy | Mostly accurate | Fact-check M4 (1/3) | for-author | — | 🟡 Fixed | Both added |
| A18 | Doc:116 a deleted branch's trace stays until a prune; a branch pushed by URL shows after a fetch | Accuracy | Mostly accurate | Fact-check M5 (2/3) | for-author | — | 🟡 Fixed | Limits line rewritten |
| A19 | Doc:117 a fetch line in the reflog does not prove that nothing was pushed from here | Accuracy | Mostly accurate | Fact-check M6 (1/3) | for-author | — | 🟡 Fixed | Reworded |
| A20 | Doc:117 other commits of this container also lack the session trailer | Accuracy | Mostly accurate | Fact-check M7 (1/3) | for-author | — | 🟡 Fixed | Author name and time zone used instead |
| A21 | Doc:201 the guard hook's trigger is wider than a policy file's name | Accuracy | Mostly accurate | Fact-check M8 (1/3) | for-author | — | 🟡 Fixed | Reworded |
| A22 | C2.1 reads good with every hook switched off, and shows only the state since the last container start | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | A line for `disableAllHooks`, `allow` and `defaultMode`; all 8 rules named as the target; limit added |
| A23 | C3's push count reaches back only as far as the reflog, about four weeks today | Security | Medium | Security 2 | for-author | — | 🟡 Fixed | Command for the oldest entry, and the limit |
| A24 | R2's replacement text shows agent-editable settings as a bound equal to the container | Security | Medium | Security 3 | for-author | — | 🟡 Fixed | Qualified in the R2 section, the F21 line, the R2 row and the script line |
| A25 | C8's command misses the 2026-12-21 finding, whose `4b.` line is worded differently; "none since the last walkthrough" is no longer true | Accuracy | Incorrect (doc only) | Orchestrator | for-author | — | 🟡 Fixed | Wider pattern; table row and counts added |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "No output" checks do not say that an error means "not checked" | Security 6 | Low | for-author | — | 🟢 Fixed |
| C2 | Untracked files git does not ignore are outside C2.4; per-worktree config is outside C2.3 | Security 7 | Informational | for-author | — | 🟢 Fixed for the first; the second needs a planted setting, out of scope under constraint S1 (`docs/constraints.md`: gates guard against honest slips, not a hostile author) |
| C3 | "Outside the sandbox" label brings back the word the doc corrects | API 4 | Minor | for-author | — | 🟢 Fixed |
| C4 | C8's start date breaks the "last walkthrough" rule | API 5 | Minor | for-author | — | 🟢 Fixed |
| C5 | S-numbers, steps 4 and 4b, Q-103 and Q-457 not glossed | API 6 | Minor | for-author | — | 🟢 Fixed |
| C6 | Two wordings of R2's bound, one unmarked | API 7 | Informational | for-author | — | 🟢 Fixed |
| C7 | C2.3 misses settings kept for one worktree; its output has no mask; `git ls-files` would run a planted `core.fsmonitor` | Security 4, 7 | Low | for-author | — | 🟢 Fixed |
| C8 | R2's trigger is wider than what C2 looks at (agents, commands, rules, plugins) | Security 5 | Low | for-author | — | 🟢 Fixed |
| C9 | C8's "checks still run" has no command | Security 6 | Low | for-author | — | 🟢 Fixed |
| C10 | The November doc's entry template still sends the owner to the replaced checks | API 1 | Minor | for-author | — | 🟢 Fixed |
| C11 | R8's trigger conflicts with the new C8 | API 2 | Minor | for-author | — | 🟢 Fixed |
| C12 | C3 points to the C3 it replaces for the host checks; Files read misses cited files | API 3, 4 | Minor | for-author | — | 🟢 Fixed |
| C13 | "The hooks" is wider than the two that refuse; script timing; literal date; layout | API 5 to 8 | Informational | for-author | — | 🟢 Timing noted; the brief asked for "the hooks"; the last two need no change |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

To be filled by the confirming pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Prose only: one research document, no logic, query or dependency change | `git diff --stat` shows only `docs/working/research-2026-12-22-threat-model-checks-refresh.md` |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | doc:3, 165 | Fact-check 1, API 2 | same finding from two sources (A1) |
| 2 | doc:86-98 | Security 1, 2, 4; fact-check 13 | distinct defects: each names its own mechanism and fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
