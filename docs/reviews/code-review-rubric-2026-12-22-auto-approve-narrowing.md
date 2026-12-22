Commit: 5949d959
Loop-pass short-circuit: used at 629b62ed
Fact-check runs: 1, 3
# Code Review Rubric

**Scope:** fix/auto-approve-narrowing, `main...HEAD`: pass 1 at 629b62ed (full branch, `--loop-pass`, k=1, short-circuited after fact-check; security ran because the hook is an enforcement file); pass 2 at 5949d959 (full branch, k=3, full panel) | **Reviewed:** 2026-12-21 | **Status: 🟡 CONDITIONAL PASS** — 0 red, 0 amber open; pass 2 found a red, now fixed, so one more confirming pass follows

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `sed -bi s/a/b/ $X` was still approved under an Edit deny: the option cluster pattern left out GNU sed's `b` | Hook behaviour | Incorrect (high confidence) | Fact-check claim 19a (executed) | `hooks/auto-approve-allowed-commands.sh:728` | for-author | — | ✅ Fixed: any cluster letter but e, f, l (which take an argument); bats case |
| R2 | A session folder whose name ends in a newline got its neighbour's rules: silent before, `allow` after | Hook behaviour | Incorrect (high confidence) | Fact-check claim 1 (executed) | `hooks/auto-approve-allowed-commands.sh:199` | for-author | — | ✅ Fixed: the newline is kept, and the reader refuses such a path; bats case |
| R3 | A plain clone could make its own tracked `settings.local.json` count without trust, by shipping `.claude` as a git repository of its own, so that git said "not tracked" | Security | High | security-reviewer finding 1 (executed) | `hooks/auto-approve-allowed-commands.sh:183-189` | for-author | — | ✅ Fixed: the local file needs trust too and git is no longer asked; bats case |
| R4 | "What the hook cannot tell is untrusted" was false: when git gave no answer (another owner, `GIT_CEILING_DIRECTORIES`, no git), a subfolder's own trust record counted | Hook behaviour | Incorrect (high confidence) | Fact-check pass 2, r3 claim 16a (executed) | `hooks/auto-approve-allowed-commands.sh:203-206` at 5949d959 | for-author | — | ✅ Fixed: the trust key comes from `.git` entries, not from git; bats case |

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
| A14 | A clone's subfolder shaped like a bare repository could name a trusted neighbour as its main checkout and get its own rules used | Security | Medium | security-reviewer pass 2, finding 1 (executed through `git clone`) | for-author | — | ✅ Fixed | Same fix as R4; bats case. It also closes C1 |
| A15 | When the session's folders are unknown, an Edit deny in them was dropped silently | Security | Medium | security-reviewer pass 2, finding 2 (executed) + fact-check r2 claim 8 | for-author | — | ✅ Fixed | A deny is assumed then; bats case |
| A16 | Research doc says a `Bash(...)` ask rule against a hook `allow` was not probed; probe P4c did, and the rule held | Docs | Incorrect (doc-only) | Fact-check pass 2, r1 claim 23b, r2 claim 24 | for-author | — | ✅ Fixed | Narrowed to `Edit(...)` ask rules |
| A17 | The "approves less" lists omit a session that moved to another worktree or repository | Docs | Mostly accurate | Fact-check pass 2, all three (+ tech-debt D1) | for-author | — | ✅ Fixed | One list, in the hook's header; the research doc points to it |
| A18 | A settings file in a folder that cannot be searched counted as missing, so approvals went on | Hook behaviour | Mostly accurate | Fact-check pass 2, r1 claim 6, r2 claim 6 (executed) | for-author | — | ✅ Fixed | Approves nothing; bats case |
| A19 | Bats names said more than the tests proved: git variables, "trusted or not", repository-root deny lookup, newline guard | Tests | Mostly accurate | Fact-check pass 2, r1 claim 27, r2 claim 26, r3 claims 20 and 21 | for-author | — | ✅ Fixed | Cases rewritten; each guard removed in turn makes one fail |
| A20 | Header: `null` and empty stdin exit 0; a writer named by a glob is an unlisted residual; "a BOM" was dropped from the residuals though jq accepts one in the global file | Docs | Mostly accurate | Fact-check pass 2, r1 claims 1, 4, 7 | for-author | — | ✅ Fixed | |
| A21 | Research doc: "every row probed" should be "every write row"; bats section comment | Docs | Mostly accurate | Fact-check pass 2, r2 claim 19, r1 claim 26 | for-author | — | ✅ Fixed | |
| A22 | The header's usage example gives no answer for project rules without `CLAUDE_PROJECT_DIR` | API | Inconsistent | api-consistency-reviewer 1 (executed) | for-author | — | ✅ Fixed | |
| A23 | `hooks/wiring.json:48-49` says the hook does not read deny rules; the follow-up list omitted it | API | Inconsistent | api-consistency-reviewer 2 | for-author | — | ✅ Fixed | The file is outside this unit's paths; named under "For the dev cycle" |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | An unpacked archive (not a clone) with a hand-made `.git` naming a trusted repository's path gets that repository's trust | security-reviewer finding 5 | Informational | for-orchestrator-synthesis | — | Fixed: a `.git` directory's `commondir` is not read, and a `.git` file counts only if the main checkout lists that worktree back |
| C2 | A hook `allow` skips an `ask` rule: with `ask: ["Edit(...)"]`, `cp` onto the path runs unprompted (confirmed on 2.1.354, `runs/auto-approve-narrowing-2026-12-22/ask-edit.out.txt`) | security-reviewer, untested candidates | — | for-author | — | Deferred: older than this branch and outside the brief's three cases; under "For the dev cycle" |
| C3 | `--permissions` skips the trust and Edit-deny checks without saying so | api-consistency-reviewer 3 | Minor | for-author | — | Fixed: said in the option's text |
| C4 | `--debug` does not say why a project file is not used | api-consistency-reviewer 4 | Minor | for-author | — | Fixed: one line with the folder, repository and trust key |
| C5 | The dependency line omits git, whose version mattered | api-consistency-reviewer 5 | Minor | for-author | — | Fixed: git listed; the call that needed 2.31 is gone |
| C6 | The header does not name the trust record's file | api-consistency-reviewer 6 | Informational | for-author | — | Won't-Fix: the comment on `workspace_trusted` and the research doc's table name it |
| C7 | The trust lookup adds a `jq` that reads all of `.claude.json` on every Bash call in a project with a settings file | performance-reviewer 1 | Low | for-author | — | Won't-Fix: bounded, and the reviewer calls it acceptable; cost stated in the research doc |
| C8 | "Small" was not supported by the recorded timing; the header's cost note stops in September | performance-reviewer 2, 3 | Informational | for-author | — | Fixed in the research doc; the header note is dated and stays |
| C9 | Denies spelled `Write(...)` or `Read(...)` are not seen; whether Claude Code applies them to Bash writes was not measured | security-reviewer pass 2, finding 3 | Informational | for-orchestrator-synthesis | — | Deferred: named in the research doc's bypass table |
| C10 | Two over-approvals remain (exact `Bash(X)`, `Edit` ask rules), and the wiring guide's line 210 becomes false | tech-debt-triage D2, D3 | — | for-orchestrator-synthesis | — | Deferred: under "For the dev cycle" |
| C11 | The hook re-implements Claude Code's trust lookup, checked by hand per release | tech-debt-triage D4 | — | for-orchestrator-synthesis | — | Deferred: Q-475 (the owner's open question on keeping, retiring or redesigning the hook) decides it |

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

All core critics ran in pass 2; no skips applied. (Pass 1 short-circuited after a red and ran security only.)

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 2 | `hooks/auto-approve-allowed-commands.sh:190-234` at 5949d959 | R4, A14, A15 | One cause: git was asked, from inside an untrusted folder, whose workspace it is. The question now goes to the `.git` entries |
| 1 | `hooks/auto-approve-allowed-commands.sh:178-228` | R2, R3, A1, A2, A3 | One rewrite: both project files need trust, git's tracking answer is not used, and the session's other folders are read for denies |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
