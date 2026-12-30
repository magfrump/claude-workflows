Commit: 70bc3ec8
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `main...fix/memory-review-large-diff`, full branch (three passes) | **Reviewed:** 2026-12-29 | **Status: 🟡 CONDITIONAL PASS** — loop ended after iteration 3 of 3 (exit 3: the last pass's findings are fixed). Its fixes (ec7bf2f0 and the commit after it) were read by no full pass, only by the drift check and, for ec7bf2f0, by a fact-check of its main claims. A9 to A11 ship as acknowledged known issues

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | A discard moved the mounted memory folder away, so a running container kept the discarded memory and the next session read it. On main already; this branch sends more changes to the discard | Security | High | security 1 | `devcontainer-config/cc-isolated.sh`, `memory_discard` | for-author | — | Fixed: the folder is emptied in place. A host check is owed (research doc, "For the dev cycle") |
| R2 | The first version of the R1 fix let git refill the mounted folder in place. A process still running in the container could swap a folder for a link and so make git write to a host file outside it. Added by this branch | Security | High | security 1 (pass 2) | `devcontainer-config/cc-isolated.sh`, `memory_discard` | for-author | — | Fixed: git writes beside the folder and the result is moved in; test, and a probe with a live process (20 of 20 tries left the outside folder alone; before, the first try wrote to it) |
| R3 | Two tests could not fail on what they name: with the folder replaced, or with Claude started after a failed review, all tests passed | Tests | Incorrect | fact-check r1 10, 12 (pass 2) | `test/cc-memory.bats` | for-author | — | Fixed: each condition on its own line; both changes to the launcher now fail a test |
| R4 | A `head` that could not write was ignored, so a keep could commit text nobody saw. Added by this branch | Security, error handling | Medium / Incorrect | fact-check r2 16, security 1 (pass 3) | `devcontainer-config/cc-isolated.sh`, `memory_review` | for-author | — | Fixed in ec7bf2f0: `head … && cat`; test row `head` |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The new ERROR line told the owner to move the store aside while the container still had it mounted, and said "nothing was started" although the container was | Security, API | Medium / Inconsistent | security 2, api 1, fact-check 3a and 3b | for-author | — | Fixed: "not starting Claude Code", and the line names the command that recreates the container | — |
| A2 | No test failed when only the shown diff, or only the count, failed; two docs said there was one | Accuracy | Incorrect | fact-check 7, 13b, 5 | for-author | — | Fixed: rows `count` and `shown` | — |
| A3 | A discard that failed halfway did not say where the memory went | API | Inconsistent | api 2 | for-author | — | Fixed: the message names the folder; test | — |
| A4 | The research doc said the owner must change permissions before moving the store | Accuracy | Incorrect | fact-check 21 | for-author | — | Fixed: the discard now restores the permission, and the note is gone | — |
| A5 | "Only through `run`" was not true of two calls in the old tests | Accuracy | Incorrect | fact-check 11 | for-author | — | Fixed | — |
| A6 | The list of paths that end the launcher left out output that cannot be written; the new handler's own `echo` could end it | Error handling | Mostly accurate / Informational | fact-check 14, security 6 | for-author | — | Fixed: `\|\| :` on the handler, row added | — |
| A7 | Doc wording: Ctrl-C at the question, the pipe table, a second launcher, "about 800 KB" | Accuracy | Mostly accurate | fact-check 6, 16, 18b, 23 | for-author | — | Fixed | — |
| A8 | Commit 1fe1614a says 141 follows "past that size"; just past it the result varied and the cut was silent. Its trailer says the install probe runs the launcher, but the probe exits before the review | Accuracy | Mostly accurate | fact-check 24, 25 | for-author | — | Fixed: stated right in the research doc and in the next commit's trailer | — |
| A12 | A FIFO named `.gitattributes` made `git add` wait for ever, so the scan did not run. On main already | Security, performance | Medium | fact-check r1 1, security 3, performance 1 (pass 2) | for-author | — | Fixed: special files are looked for before git runs; test | — |
| A13 | `chmod -R` on the live folder could change the mode of a host file outside it | Security | Medium | security 2 (pass 2) | for-author | — | Fixed: only the folder and its top-level folders, and only when the owner lacks a permission. What is left can only add the owner's own permissions to a file the owner has | — |
| A14 | The notice did not say where the rest of the change can be read | API | Inconsistent | api 1 (pass 2) | for-author | — | Fixed: it names the folder and says to use an editor | — |
| A15 | Wording: the two "did not finish" messages, the list of paths before the scan, Ctrl-C while staging, the kept copy's permissions, `ident`, the rollback line, "a test for each step" | Accuracy | Mostly accurate / Stale | fact-check r1 4, 9, 13, 21, 22, 26; r2; r3 2, 6, 9, 10b, 17b, 20, 24 (pass 2) | for-author | — | Fixed; tests added for each step inside the discard | — |
| A16 | The docs did not list host-side writes into a folder the session can change | Accuracy | Informational | security 6 (pass 2) | for-author | — | Fixed: a row in the pre-mortem | — |
| A17 | A FIFO named `.gitattributes` in the folder the launcher was started from (often the checkout) made `git diff --cached` wait for ever. On main already | Security | Medium / Incorrect | fact-check r2 21, security 3 (pass 3) | for-author | — | Fixed in ec7bf2f0: git runs from the store's `git` folder; test. The api critic showed that the first plan, to run it from the store's root, had the same hole for kept copies | — |
| A18 | git still read in the mounted folder during a discard's refill, so a live process could hang it with a FIFO | Security | Medium | security 2 (pass 3) | for-author | — | Fixed in ec7bf2f0: the refill folder is git's work tree for that step; test | — |
| A19 | Wording: the comment above `memory_root`, the FIFO comment, the list of failing tests, Ctrl-C during `find`, very large files, the `chmod` row, "a test for each step", line counts | Accuracy | Stale / Mostly accurate | fact-check r1 1, 12, 17, 25 to 27; r2 1, 12, 13, 15, 17, 23; r3 1, 7, 12, 14, 15, 18, 23, 26 (pass 3) | for-author | — | Fixed in ec7bf2f0; tests added for the non-recursive `chmod` and the second move | — |
| A20 | An edit of a kept file in the same second as the keep, to the same size and with the old time put back, was never shown. On main already | Security | Incorrect | submitted claim 38b, a security endorsement refuted by the fact-check (pass 3) | for-author | — | Fixed after ec7bf2f0: each review starts from a fresh index; test | — |
| A9 | A `.gitattributes` with `ident` hides text from the review | Security | Medium | security 3 | for-orchestrator-synthesis | — | Acknowledged | On main, not touched here. Follow-up filed in the research doc's "For the dev cycle" and in the ready marker. Reopen when `mgit` or `memory_prepare` changes |
| A10 | Keep accepts bytes that were not shown | Security | Medium | security 4 | for-orchestrator-synthesis | — | Acknowledged | The brief asks that keep work on a long change. The notice gives the exact amount before the question, and the default is discard. Reopen if a kept long change ever holds something the owner did not expect |
| A11 | A process left in the container can change memory after it was shown | Security | Medium | security 5 | for-orchestrator-synthesis | — | Acknowledged | On main. A discard has it too: such a process can put a file back. Follow-up filed in the same two places (pause the container during the review). Reopen when the keep step or the discard changes |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The "unlistable folder" message names the whole tree, not the folder | api 3 | Minor | for-author | — | Acknowledged: the kept copy can be looked through; no line to spare |
| C2 | Whole-launcher tests used `main:` where the sibling file uses `launch:` | api 4 | Minor | for-author | — | Fixed |
| C3 | The comment did not say what a non-zero status means | api 5 | Informational | for-author | — | Fixed |
| C4 | The usage guide does not describe the memory review | api 6 | Informational | for-orchestrator-synthesis | — | Deferred: older gap, outside `Paths:`; in "For the dev cycle" |
| C5 | A single file over about 1 GB cannot be diffed, so its review never finishes | performance 1 | Low | for-orchestrator-synthesis | — | Acknowledged: the same before; now in the plan's risks and in "For the dev cycle" |
| C6 | Very large changes take about 1.3 to 2.2 times as long; memory use is unchanged; the tests add about 6 s | performance 2 to 5 | Informational | for-author | — | Acknowledged: no change advised |
| C8 | The refusal was one very long line, stopped before the relaunch, and did not say the store holds the discarded copies | api 2, 4 (pass 2) | Minor | for-author | — | Fixed |
| C9 | The list of shapes above `memory_root` left out the unlistable folder | api 3 (pass 2) | Minor | for-author | — | Fixed |
| C10 | `teardown` had no guard on its `chmod` | api 5 (pass 2) | Informational | for-author | — | Fixed |
| C11 | A discard now takes time per file and is no longer one atomic step; discarded copies are never cleaned up (as on main) | performance 4, 5 (pass 2) | Informational | for-orchestrator-synthesis | — | Acknowledged: about 1 s for 20,000 files; the message says what a half-finished discard leaves |
| C12 | The move back in could stop at a question from `mv` about a read-only file | security 4 (pass 3) | Low | for-author | — | Fixed: `mv -f`; test |
| C13 | A refill that fails left its partial copy behind | performance 1 (pass 3) | Low | for-author | — | Fixed: it is removed; test |
| C14 | `mgit`'s comment did not say that a caller may name another work tree | api 2 (pass 3) | Minor | for-author | — | Fixed |
| C15 | The refusal's layout differed from its neighbours' | api 3 (pass 3) | Minor | for-author | — | Fixed |
| C18 | A first `git init` that failed was no longer tried again (new in ec7bf2f0) | submitted claim 45 (pass 3) | Low | for-author | — | Fixed: the empty folder is removed; test |
| C16 | A relative `CC_MEMORY_ROOT` no longer works | performance 2, api 1 (pass 3) | Informational | for-orchestrator-synthesis | — | Acknowledged: the default is absolute, and the value is also a mount source |
| C17 | Streams of two discard messages differ (as on main); `launch` is also a helper in a sibling test file; no severity word on the exit-side line | api 4 to 6 (pass 3) | Informational | for-author | — | Acknowledged: no change advised |
| C7 | Two claims about other tools in the design table (`awk`, shell variables) were not verified | fact-check 18a | Unverifiable | for-author | — | Acknowledged: the decision rests on other reasons |

---

## ↩️ Considered Overrides

Scan: pre-filter, 95 of 1205 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A long change ends the review as a short one does, in both modes and for each answer | ✅ Confirmed | `test/cc-memory.bats` — `@test "a long change: keep, discard and no terminal end as for a short one, in both modes"`; all 12 rows of the before/after table were run again on both launchers | fact-check r1 13, r2 18, r3 19 (executed) | for-orchestrator-synthesis |
| The notice appears past 200,000 bytes and not at 200,000, with the right count | ✅ Confirmed | `test/cc-memory.bats` — `"the last 1 of its 200001 bytes are not shown"`; limits off by one either way fail that test | fact-check r1 8, r2 8, r3 9 (executed) | for-orchestrator-synthesis |
| A change under the limit prints the same bytes as before | ✅ Confirmed | `docs/working/research-2026-12-29-memory-review-large-diff.md` — "A change under the limit prints what it printed before."; `cmp` at 8,000 lines and at 200,000 bytes. Trees with special files are the stated exception | fact-check r1 15, r2 19, r3 21 (executed) | for-orchestrator-synthesis |
| A review that does not finish refuses the launch before a session (exit 1) and lets the exit scan run after one | ✅ Confirmed | `devcontainer-config/cc-isolated.sh` — `memory_review "$pid" exit \|\| echo "memory: the review did not finish;`; the real `main` with container steps stubbed. Not run in a container | submitted claim 40 (executed) | for-orchestrator-synthesis |
| No other pipe in the launcher has a reader that stops early | ✅ Confirmed | `rg -n '\|' devcontainer-config/cc-isolated.sh`: every reader is in the research doc's table, and only the old `head -c` stopped early | fact-check r1 18, r2 22, r3 24 (static) | for-orchestrator-synthesis |
| The launcher grows by about three lines | ✅ Confirmed | `git diff --numstat main -- devcontainer-config/cc-isolated.sh` → 35 added, 32 removed after the last fix | orchestrator, by command | for-orchestrator-synthesis |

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
| 1 | `devcontainer-config/cc-isolated.sh`, the two calls in `main` | A1, A6 | distinct defects: a wrong instruction, and an unguarded `echo` |
| 2 | `devcontainer-config/cc-isolated.sh`, `memory_discard` | R1, A3 | distinct defects: each states its own cause and fix |
| 5 | `devcontainer-config/cc-isolated.sh`, git's reads of `.gitattributes` | A9, A12, A17, A18 | one cause (git reads attribute files a session can write), four places; three are fixed, and `ident` (A9) has a filed fix |
| 4 | `devcontainer-config/cc-isolated.sh`, `memory_discard` | R2, A13, A11 | one cause (the launcher works in a folder a running container can change), three effects; the first two are fixed, and the third has one follow-up: pause the container |
| 3 | `devcontainer-config/cc-isolated.sh`, the diffs in `memory_review` | A2, A9, A10 | distinct defects: a test gap, an attribute, and the limit itself |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
