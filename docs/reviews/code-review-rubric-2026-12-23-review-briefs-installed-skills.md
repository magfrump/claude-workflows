Commit: 325e6608
Fact-check runs: 1

# Code Review Rubric

**Scope:** fix/review-briefs-installed-skills, main...HEAD | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) open after fixes; the confirming pass follows

Reviewer skill files: every review agent was given its installed file under `/home/node/.claude/skills/`, none from this branch.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The fallback let any reviewed repo's own `skills/<name>/SKILL.md` become a reviewer's instructions, where main skipped the critic (`skills/code-review/SKILL.md:48`) | Security | Medium | security-reviewer 1 | for-author | — | Fixed | 8235ea29: checkout only in claude-workflows, else skip and name the gap |
| A2 | Files a skill names by bare path (`guides/skill-recovery.md`) were not covered, and no dispatch step passed the linked-files rule on (`skills/code-review/SKILL.md:45`) | Security | Medium | security-reviewer 2 | for-author | — | Fixed | 8235ea29: "links to or names", and a clause in all four dispatch steps |
| A3 | The fallback line had no fixed form and neither rubric format mentioned it (`skills/code-review/SKILL.md:50`) | API consistency | Inconsistent | api-consistency-reviewer 1 | for-author | — | Fixed | 8235ea29: `Skill file:` line, named beside both templates |
| A4 | "132 of those 141" counted one loop that named only a relative path (research doc :21) | Accuracy | Mostly Accurate | Fact-check 5 | for-author | — | Fixed | 8235ea29 |
| A5 | The loop prompt names no `SKILL.md` but does name `references/rubric.md` by a relative path (research doc :27) | Accuracy | Mostly Accurate | Fact-check 7b, security-reviewer 5 | for-author | — | Fixed | 8235ea29: said, and listed for the dev cycle |
| A6 | A quotation dropped a word (research doc :49) | Accuracy | Mostly Accurate | Fact-check 13 | for-author | — | Fixed | 8235ea29 |
| A7 | H2 was given as "named" only, though it also says "refuses" (research doc :53) | Accuracy | Mostly Accurate | Fact-check 14 | for-author | — | Fixed | 8235ea29 |
| A8 | The count recipe printed neither the paths nor the start times its reading steps need (research doc :146) | Accuracy | Mostly Accurate | Fact-check 20b, performance-reviewer 1 | for-author | — | Fixed | 8235ea29 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | No place in the order for a critic the user names from elsewhere | api-consistency-reviewer 2 | Minor | for-author | — | Fixed (8235ea29) |
| C2 | "Exists in neither copy" against three places | api-consistency-reviewer 3 | Minor | for-author | — | Fixed (8235ea29) |
| C3 | Plan-summary steps did not list the disclosure | api-consistency-reviewer 4 | Minor | for-author | — | Fixed (8235ea29) |
| C4 | Pins missed the linked-files sentence and the fallback order | security-reviewer 3, Fact-check 19 | Low | for-author | — | Fixed (8235ea29) |
| C5 | H1 missing from the design choice's constraints | security-reviewer 4 | Informational | for-orchestrator-synthesis | — | Fixed (8235ea29) |
| C6 | Router skills still offer this repo's own workflow files | api-consistency-reviewer 5 | Informational | for-orchestrator-synthesis | — | Acknowledged: outside the brief; research doc, search item 1 |
| C7 | `~/.claude/skills` link is writable by the session user, out of scope (constraints S1) | security-reviewer 6 | Informational | for-orchestrator-synthesis | — | Acknowledged: needs a hostile loop |
| C8 | About 1 KB more text per skill load; 0.45 s more test time | performance-reviewer 2, 3 | Informational | for-orchestrator-synthesis | — | Acknowledged: no action asked |

---

## ↩️ Considered Overrides

Scan: pre-filter, 184 of 1150 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

Left to the confirming pass.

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
| 1 | `skills/code-review/SKILL.md:41-52` | A1, A2, A3, C1 | distinct defects: each states its own mechanism and fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
