Commit: 2f6eb18c
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `main...HEAD` (full branch) | **Reviewed:** 2026-12-25 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 (Iteration 1 of 3) at f33239db: fact-check k=1, security, API consistency, performance.
Pass 2 (Iteration 2 of 3) at a9a4feaf, run as a confirming pass: fact-check k=3, the same critics. It raised A2 and A3, so a third pass follows; the critics' routed endorsement claims waited for that pass.
Pass 3 (Iteration 3 of 3, the last) at 2f6eb18c, a confirming pass: fact-check k=3, the same critics, and the security critic's three endorsement claims checked by running them. It raised A4, A5 and A6, all fixed.
Outcome: exit 3, last pass's findings fixed. No pass has read the fixes for A4, A5, A6, C15 and C16; the tests and the fix-drift check have run on them.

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
| A2 | `guides/owner-questions.md:3` says the text below is "unchanged except" three edits; this branch adds a sentence there | Docs | Stale | Fact-check claim 1 (pass 2), api-consistency 3 | for-author | — | ✅ Fixed | "Later edits aside" added |
| A3 | The warning says no row starts like the option row, also when one stands inside a code fence | Docs | Mostly accurate | Fact-check claim 2 (pass 2), api-consistency 5 | for-author | — | ✅ Fixed | the message says "no row outside a code fence" |
| A4 | `next-id`'s comment says a stderr that cannot be written does not fail the command; a pipe whose reader has left still ends it with SIGPIPE, after the ID is out | Docs | Mostly accurate | Fact-check claim 1 (pass 3), api-consistency 2 | for-author | — | ✅ Fixed | the comment says "a closed or full stderr"; no caller merges the streams |
| A5 | The guide and the usage text say `check` warns where it could not look for a table; an entry after the line the reader stopped at is refused as unplaced instead | Docs | Mostly accurate | Fact-check claims 2 and 3 (pass 3) | for-author | — | ✅ Fixed | both now say "the fence reader stopped in or right after" |
| A6 | The guide says nothing runs `check` for you elsewhere; the board does (older text on the line this branch edits) | Docs | Mostly accurate | Fact-check claim 4 (pass 3) | for-author | — | ✅ Fixed | the board is named |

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
| C10 | The warning says the guide tells when an entry needs no table, but the guide gives such a question another route | api-consistency 1 (pass 2) | Minor | for-author | — | ✅ Fixed: the message names the route |
| C11 | The "unchecked" warning does not name the guide; usage text and guide do not mention it | api-consistency 2 (pass 2) | Minor | for-author | — | ✅ Fixed |
| C12 | `next-id` exits 1 when its stderr cannot be written | security 1 (pass 2) | Informational | for-author | — | ✅ Fixed, with a test |
| C13 | Research doc: the skip line, the FP-194 line, the list of texts that name `check`, the test-run line, and a `grep` that misses the "unchecked" wording | Fact-check claims 3, 4, 5, 7, 8 (pass 2) | Mostly accurate, Unverifiable (loop's own record) | for-author | — | ✅ Fixed |
| C14 | `next-id` prints the script's first `→` line on stderr | api-consistency 4 (pass 2) | Informational | for-author | — | No action: the critic asks for none |
| C15 | The usage text's "or none that could be looked for" is hard to read | api-consistency 3 (pass 3) | Informational | for-author | — | ✅ Fixed with A5 |
| C16 | The new warnings make `check` exit 1 when stderr is closed or full, though the usage text says "never fails" | security 1 (pass 3) | Informational | for-author | — | ✅ Fixed: `\|\| true` on both lines; a test covers the first (an unclosed fence also draws an older warning that still fails there) |
| C17 | "Options in prose" for nine early entries; several are yes/no questions that never list options | Fact-check caveat (pass 3) | Informational (loop's own record) | for-author | — | Won't-Fix: the flag is right either way |
| C18 | `next-id` runs a command placed in a malformed entry ID (bash arithmetic) | Fact-check escalation (pass 3), older than this branch | Informational | for-orchestrator-synthesis | — | Defer: outside this unit; written up in the research doc for the dev cycle |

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

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Shell syntax in an entry ID is printed by `check` and not run | ✅ Confirmed | `scripts/questions.sh:425`, `495-501` at 2f6eb18c: 12 such IDs through both warnings, 24 runs, none ran | Fact-check claim 27 (executed; `check` only) | for-orchestrator-synthesis |
| The repository being checked does not choose the guide path | ✅ Confirmed | `scripts/questions.sh:100`: a decoy guide was ignored | Fact-check claim 28 (executed; does not cover a copy of `scripts/` without `guides/`) | for-orchestrator-synthesis |
| With a writable stderr the warning leaves `check`'s exit status alone | ✅ Confirmed | `scripts/questions.sh:493-502`: main's script and this one agree on 450 generated files and 32 versions of the real ones | Fact-check claim 29 (executed) | for-orchestrator-synthesis |
| The archive counts: 405 judgment entries, 13 flagged, 0 of the last 100 | ✅ Confirmed | recomputed by all three replicates | Fact-check claim 12 | for-orchestrator-synthesis |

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
