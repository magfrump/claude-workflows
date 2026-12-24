Commit: 648858c6
Loop closed at 648858c6
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `main...research/auto-approve-widening` (one new document) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

"DOC" is `docs/working/research-2026-12-23-auto-approve-widening.md`. Line numbers in A1 to A9 and C1 to C7 are those of 9c81fdca (pass 1); A10 to A13 and C8 to C10 those of 86e3c846 (pass 2); the rest those of 648858c6 (pass 3, the confirming pass). The pass 3 fixes are in the commit that adds this version, and no later pass read them; the new facts in them were checked by the submitted-claims run.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | None | | | | | | | |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | "No approval can lift a guard ask": a `PermissionRequest` hook does, 9 of 9 (DOC `:13`, `:178`, `:262`) | Accuracy, security | Incorrect; Medium | Fact-check 5 and 38, security 6 | for-author | — | ✅ Fixed | Named in both fact tables and the draft, and rejected with reasons |
| A2 | "174 run an interpreter" counts `.sh` file names; about 100 (DOC `:131`) | Accuracy | Incorrect | Fact-check 20c | for-author | — | ✅ Fixed | |
| A3 | Claude Code's "cannot be checked" reason is given for 134 of 323, not "most" (DOC `:131`) | Accuracy | Incorrect | Fact-check 20d | for-author | — | ✅ Fixed | All three reason counts are given |
| A4 | "The classifier still sees each call" is false for most file-tool writes (DOC `:157`) | Security | Medium | Security 1 | for-author | — | ✅ Fixed | Replaced by a table of who judged each kind |
| A5 | Dropping the ask also opens a project's own settings and hooks, unsaid (DOC `:157`, `:267`) | Security | Medium | Security 2, fact-check 26 | for-author | — | ✅ Fixed | |
| A6 | The scratch exemption covered all of `jobs/`, which holds job state (DOC `:156`, `:266`) | Security | Medium | Security 3 | for-author | — | ✅ Fixed | Narrowed to `jobs/ID/tmp/` |
| A7 | The scratch exemption's risk is understated and its "today" cell is wrong for settings files (DOC `:156`, `:266`) | Security | Medium | Security 4, fact-check 37 | for-author | — | ✅ Fixed | |
| A8 | The Q-475 draft names two of three leaks (DOC `:237`) | Security | Medium | Security 5 | for-author | — | ✅ Fixed | |
| A9 | Small inaccuracies: what the 30 commands wrote, end time, the 24/6 split, hook time, the 8 rules' gain, "12 such calls", 23 and 2, the Dockerfile, the draft's title | Accuracy | Mostly accurate | Fact-check 2, 7b, 12, 18, 20a, 22, 29, 32, 33, 34 | for-author | — | ✅ Fixed | |
| A10 | The guard-table cells "only a script run by path" and "nothing plain", and "the one check", are wrong: links, archives, folder copies and `git checkout` pass the guard (DOC `:160`, `:161`, `:181`) | Accuracy, security | Incorrect | Fact-check r1 22b and 23, r2 21 and 22, r3 20 and 21 | for-author | — | ✅ Fixed | The routes are listed once, above the table |
| A11 | "A memory edit would meet no check at all": the audit hook scans it afterwards (DOC `:173`, `:287`) | Accuracy | Incorrect | Fact-check r3 23b and 34, r2 24 and 31, r1 31b | for-author | — | ✅ Fixed | |
| A12 | The scratch exemption would also cover a repository worktree checked out in scratch, whose files reach main (DOC `:160`, `:185`, `:286`) | Security | Medium | Security pass 2, 1 | for-author | — | ✅ Fixed | A worktree keeps its ask, in the option, the design rules and the draft |
| A13 | Smaller: 98 is 88; the sample's filter; the share of hook time saved; "no ask" holds in `auto` mode only; the audit hook's row | Accuracy | Mostly accurate | Fact-check r1 24, r2 11, r3 7, 12b, 22, 33a | for-author | — | ✅ Fixed | |
| A14 | "As 6 did" counts writes; two agents waited, 28 and 18 minutes (DOC `:299`) | Accuracy | Incorrect | Fact-check 42 | for-author | — | ✅ Fixed | |
| A15 | "The classifier still judges those shell commands" is false for a simple relative `sed -i` or redirect onto a skill (DOC `:158`) | Accuracy, security | Incorrect | Fact-check 22 | for-author | — | ✅ Fixed | Also in option G3's row, as the security critic asked |
| A16 | "The recorded folders are gone": 31 of the 37 files remain, none in a worktree (DOC `:195`) | Accuracy | Incorrect | Fact-check 32 | for-author | — | ✅ Fixed | |
| A17 | The first fix for A15 also named a copy onto an instruction file, which the guard does ask about | Accuracy | Incorrect | Submitted claim 45b | for-author | — | ✅ Fixed | The phrase was removed before the commit |
| A18 | Smaller: memory writes that are refused; `TODO(N2)`; one job folder only; "only stop"; row 23; `-m 1`; Write and Edit only; "most skills"; a row label (DOC `:42`, `:155`, `:156`, `:172`, `:191`, `:200`, `:215`, `:297`, `:298`) | Accuracy | Mostly accurate | Fact-check 6, 19 to 21, 25, 27, 33, 37, 41, 43 | for-author | — | ✅ Fixed | |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The guard draft quotes waits over an hour that belong to the shell commands (DOC `:259`) | performance 1 | Low | for-author | — | Fixed |
| C2 | The hook's cost per call is missing from the Q-475 draft (DOC `:228`, `:243`) | performance 2 | Low | for-author | — | Fixed |
| C3 | "The time saved is less" understates the saving (DOC `:98`) | performance 3 | Informational | for-author | — | Fixed |
| C4 | Claude Code's own check might still prompt on 6 of the 37 (DOC `:156`) | security 7 | Low | for-author | — | Fixed: 24 such writes ran in `auto` mode without a prompt |
| C5 | Design notes lack two path rules (DOC `:168`) | security 8 | Informational | for-author | — | Fixed |
| C6 | The marker invariant omits G4 (DOC `:195`) | security 9 | Informational | for-author | — | Fixed |
| C7 | Not checkable from the extracted data: the hook records behind 31 and 23, and four figures in the other-hooks table (DOC `:23`, `:88-92`) | fact-check 9, 17b | Unverifiable | for-orchestrator-synthesis | — | Fixed: all three runs of pass 2 reproduced them |
| C8 | The guard draft presents the ask as complete (DOC `:278`, `:286`) | security pass 2, 2 | Low | for-author | — | Fixed |
| C9 | The guard draft leaves out the 18 to 28 minute holds, and calls 2026-12-09 unseen (DOC `:281`, `:288`) | performance pass 2, 1 and 2; fact-check r2 32 | Low | for-author | — | Fixed |
| C10 | Hook times need a range (DOC `:98`, `:263`) | performance pass 2, 3 | Informational | for-author | — | Fixed |
| C11 | The scratch exemption also covers other jobs' folders, unsaid (DOC `:164`, `:196`, `:297`) | security pass 3, 1 | Low | for-author | — | Fixed: a design rule and the risk cells |
| C12 | "Started in that folder" should be "in or below" (DOC `:164`, `:297`) | security pass 3, 2 | Informational | for-author | — | Fixed |
| C13 | Two stalls could be read as six waits (DOC `:292`) | performance pass 3, optional | Informational | for-author | — | Fixed |
| C14 | "Refused two of this unit's own read-only commands" (DOC `:236`) can be checked only from the author's session | fact-check 38 | Unverifiable | for-orchestrator-synthesis | — | Kept: the author saw the refusals |

---

## ↩️ Considered Overrides

Scan: pre-filter, 112 of 1124 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The 67 stops replay as the guard's "ask" | ✅ Confirmed | DOC `:10`, "67 calls stopped to ask"; replayed by all three runs | Fact-check 1 | for-orchestrator-synthesis |
| The auto-approve hook approved 8 commands, and each runs without it | ✅ Confirmed | DOC `:65`, "It approved 8 of 65,154 commands" | Fact-check 9 | for-orchestrator-synthesis |
| The numbers and risk statements of the Q-475 draft | ✅ Confirmed | DOC `:251-278`; each number recounted by all three runs | Fact-check 39 | for-orchestrator-synthesis |
| The guard asks for a Write to another job's script and is silent for a redirect onto it | ✅ Confirmed | `hooks/guard-trusted-writes.py:393`, "return \".claude\" in low" | Submitted claim 44, executed | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched | `git diff --stat main...HEAD` shows one new file under `docs/working/` |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | DOC `:156-157` | fact-check 25, 26; security 1 to 4, 7 | distinct defects: each names its own wrong cell and fix |
| 2 | DOC `:257-268` | fact-check 36 to 38; security 2 to 4, 6; performance 1 | distinct defects: the same corrections carried into the draft |
| 3 | DOC `:98` | fact-check 18; performance 2, 3 | distinct defects: the figure, its absence from the draft, and the wording |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
