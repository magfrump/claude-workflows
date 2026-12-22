Commit: 629b62ed
Loop-pass short-circuit: used at 629b62ed
Fact-check runs: 1
# Code Review Rubric

**Scope:** fix/auto-approve-narrowing, `main...HEAD`: pass 1 at 629b62ed (full branch, `--loop-pass`, k=1, short-circuited after fact-check; security ran because the hook is an enforcement file) | **Reviewed:** 2026-12-21 | **Status: 🟡 CONDITIONAL PASS** — 0 red, 0 amber open; the final confirming pass has not run yet

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `sed -bi s/a/b/ $X` was still approved under an Edit deny: the option cluster pattern left out GNU sed's `b` | Hook behaviour | Incorrect (high confidence) | Fact-check claim 19a (executed) | `hooks/auto-approve-allowed-commands.sh:728` | for-author | — | ✅ Fixed: any cluster letter but e, f, l (which take an argument); bats case |
| R2 | A session folder whose name ends in a newline got its neighbour's rules: silent before, `allow` after | Hook behaviour | Incorrect (high confidence) | Fact-check claim 1 (executed) | `hooks/auto-approve-allowed-commands.sh:199` | for-author | — | ✅ Fixed: the newline is kept, and the reader refuses such a path; bats case |
| R3 | A plain clone could make its own tracked `settings.local.json` count without trust, by shipping `.claude` as a git repository of its own, so that git said "not tracked" | Security | High | security-reviewer finding 1 (executed) | `hooks/auto-approve-allowed-commands.sh:183-189` | for-author | — | ✅ Fixed: the local file needs trust too and git is no longer asked; bats case |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `GIT_DIR` and similar variables in the environment make git answer for another repository: another project's trust, or "not tracked" | Security | Medium | security-reviewer finding 2 (executed) | for-author | — | ✅ Fixed | Untrusted when `GIT_DIR`, `GIT_WORK_TREE` or `GIT_COMMON_DIR` is set; bats case |
| A2 | A tracked `.Claude/settings.local.json` passes the tracking check on a case-insensitive disk | Security | Medium | security-reviewer finding 3 | for-author | — | ✅ Fixed | The tracking check is gone (R3) |
| A3 | An `Edit` deny in the main checkout is missed from a linked worktree or a session that moved | Security | Medium | security-reviewer finding 4 (executed) | for-author | — | ✅ Fixed | The session's other folders are read for Edit denies; bats cases |
| A4 | Research doc: 2.1.348's report has no hook-free `$HOME` rows, so "changed since" was wrong | Docs | Incorrect (doc-only) | Fact-check claim 7b | for-author | — | ✅ Fixed | Reworded: first measured on 2.1.354 |
| A5 | Commit 31367427's subject ("approve nothing Claude Code's own matching would not") and the same heading in the bats file claim more than the branch does | Docs | Incorrect (doc-only) | Fact-check claim 31 | for-author | — | ✅ Fixed | Bats heading reworded; the loop may not rewrite commits, so the fixing commit's body states the narrower claim |
| A6 | Bats comment still says `ask` overrides a deny and that the hook reads no deny rules | Docs | Stale | Fact-check claim 30 | for-author | — | ✅ Fixed | Reworded |
| A7 | Research doc: a subfolder's own `settings.local.json` also counts | Docs | Mostly accurate | Fact-check claim 4 | for-author | — | ✅ Fixed | |
| A8 | Header and research doc: the list of cases where the hook approves less was incomplete | Docs | Mostly accurate | Fact-check claim 5 | for-author | — | ✅ Fixed | Full list in both |
| A9 | Research doc: an untrusted project cost a second `git` call | Docs | Mostly accurate | Fact-check claim 10 | for-author | — | ✅ Fixed | That call is gone; cost line rewritten |
| A10 | Research doc: README's two conditions are no longer enough for an approval | Docs | Mostly accurate | Fact-check claim 15b | for-author | — | ✅ Fixed | README is outside this unit's paths; named under "For the dev cycle" |
| A11 | Header residuals: `sed` can get `-i` from any expansion, not only a variable; "whatever this hook answers" is untrue for `${HOME}` | Docs | Mostly accurate | Fact-check claim 19b | for-author | — | ✅ Fixed | |
| A12 | Header: a byte-order mark fails closed rather than being accepted | Docs | Mostly accurate | Fact-check claim 20 | for-author | — | ✅ Fixed | |
| A13 | A tilde after `name=` (`cp a x=~+/t`) is expanded by bash and was not seen | Hook behaviour | Mostly accurate | Fact-check claim 28 (executed) | for-author | — | ✅ Fixed | Bats case |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | An unpacked archive (not a clone) with a hand-made `.git` naming a trusted repository's path gets that repository's trust | security-reviewer finding 5 | Informational | for-orchestrator-synthesis | — | Won't-Fix: needs an author who knows the trusted path; named as what is left in the research doc's bypass table |
| C2 | A hook `allow` skips an `ask` rule: with `ask: ["Edit(...)"]`, `cp` onto the path runs unprompted (confirmed on 2.1.354, `runs/auto-approve-narrowing-2026-12-22/ask-edit.out.txt`) | security-reviewer, untested candidates | — | for-author | — | Deferred: older than this branch and outside the brief's three cases; under "For the dev cycle" |

---

## ↩️ Considered Overrides

No prior overrides matched this diff. (The log's rows on this hook, 2026-09-27 and 2026-09-28, concern deny-rule spelling, `--permissions`, FIFOs, redirect cost and `bash` pipelines, none of which this branch touches.)

---

## ✅ Confirmed Good

Left to the final pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | loop-pass short-circuit (behavioral red confirmed) | fact-check claims 1 and 19a |
| api-consistency-reviewer | loop-pass short-circuit (behavioral red confirmed) | fact-check claims 1 and 19a |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `hooks/auto-approve-allowed-commands.sh:178-228` | R2, R3, A1, A2, A3 | One rewrite: both project files need trust, git's tracking answer is not used, and the session's other folders are read for denies |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
