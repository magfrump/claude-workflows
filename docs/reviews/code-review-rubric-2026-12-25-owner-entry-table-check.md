Commit: f33239db
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...HEAD` (full branch, first pass of the loop, `--loop-pass`) | **Reviewed:** 2026-12-25 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 (Iteration 1 of 3) at f33239db: fact-check k=1, security, API consistency, performance.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `entry_sections`' comment in `scripts/questions.sh` says a reason is given "when the reader stopped inside the entry"; it is also given when the refused line is the heading that ends the entry | Docs | Mostly accurate | Fact-check claim 17 | for-author | — | ✅ Fixed | the comment now says "before or at the line that ends the entry" |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "has no options table" is also printed for a table whose rows carry no `[1]`, which reads as false to someone looking at a table | api-consistency 1 | Minor | for-author | — | ✅ Fixed: the message says which row it looked for |
| C2 | `next-id`'s stderr line starts with no marker | api-consistency 2 | Minor | for-author | — | ✅ Fixed: `→` |
| C3 | The guide's path is computed at load, so every subcommand needs `realpath` and pays two processes | security 1, performance note | Informational | for-author | — | ✅ Fixed: a function, called where the path is printed |
| C4 | The pattern's comment calls the format the guide's, but letters are accepted and the guide shows numbers | api-consistency 4 | Informational | for-author | — | ✅ Fixed: comment |
| C5 | The usage text for `next-id` is hard to parse | api-consistency 5 | Informational | for-author | — | ✅ Fixed |
| C6 | The guide is printed as a resolved path, the command as a fixed `~/.claude` spelling | api-consistency 3 | Informational | for-author | — | Won't-Fix: criterion 4 asks for a path true in a checkout and in an install; override-log row |
| C7 | A lone row such as `\| [1] footnote \|`, or a table whose first cell is a link named `a` or `1`, silences the warning | security (not raised as a finding), fact-check scope note | Informational | for-author | — | Won't-Fix: advisory, and no archived entry has such a row without a real table; override-log row |
| C8 | Research doc: `global-instructions/` listed as naming `next-id`; "last 100 (Q-404 to Q-547)" is file order; "only `next-id`'s line reaches a session" too strong | Fact-check claims 7b, 8b, 10 | Mostly accurate (loop's own record) | for-author | — | ✅ Fixed |
| C9 | The installed-layout test asserts no exit status | Fact-check scope note | Informational | for-author | — | ✅ Fixed |

---

## ↩️ Considered Overrides

Scan: pre-filter, 452 of 1192 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/questions-feedback-guard-review-fix-loop` / 2026-11-26 | `check` costs about 80 ms more per run (C34) | 🟢 → Won't-Fix | small beside the older body of `check` | Inherited; no measurable cost added |
| same | The entry-heading pattern is written out five times (C35) | 🟢 → Defer | wider than a review fix | Inherited; no copy added |
| same | Two kinds of reader over one format (C36) | 🟢 → Defer | a redesign | Inherited; the new line comes from the existing section reader |
| same | `scripts/questions.sh` is far over ~400 lines (C37) | 🟢 → Defer | the owner's call | Inherited |
| same | A `### Q-` entry in a closed fence gets no section (C45) | 🟢 → Won't-Fix | an example is not placed | Inherited; it draws no table warning either |
| `feat/build-loop-u4c` / 2026-10-13 | questions.sh's hints print `~/.claude/scripts/questions.sh` | 🟢 → Won't-Fix | script output is data | Inherited |

---

## ✅ Confirmed Good

Not collected on a loop pass; see the confirming pass.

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
| 1 | `scripts/questions.sh:328-346` | A1, C4 | distinct defects: two comments, each finding states its own fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
