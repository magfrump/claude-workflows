Commit: febb5ae9
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `main...fix/memory-review-hidden-text`, full branch (two passes: 2a260b36, febb5ae9) | **Reviewed:** 2026-12-29 | **Status: 🟡 fixes of pass 2 made, last pass next**

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | A file below a path too long for git to open is not staged; git only warns, the warning went to `/dev/null`, and the review ended in silence with the file in the tree. On main already | Security | High | security 1 (executed) | `devcontainer-config/cc-isolated.sh`, `memory_review` | for-author | — | Fixed in a328eddc: anything `git add` prints is a refusal; test |
| R2 | A 49-byte `.gitattributes` with a costly pattern keeps `git add` busy for about half an hour, longer with a few bytes more, so the review does not end and the exit scan does not run. On main already | Security, accuracy | Incorrect | fact-check r2 13 (pass 2, executed) | `devcontainer-config/cc-isolated.sh`, `mgit` | for-author | — | Fixed in a024ab71: `git add` is ended after 30 s, which is a refusal; test |
| R3 | The comment on `mgit` said nothing inherited changes what is shown; `GIT_DIFF_OPTS` dropped the context lines, and four trace variables made an ordinary keep a discard | Accuracy, error handling | Incorrect | fact-check r3 4a, r1 4 and 20 (pass 2, executed) | `devcontainer-config/cc-isolated.sh`, `mgit` | for-author | — | Fixed in a024ab71: no `GIT_` variable reaches git; test |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Two launchers share one index: one can hide the change from the other, and in 30 rounds of two reviews at once half kept nothing. On main already | Security | Medium / Mostly accurate | security 2, fact-check 2 | for-author | — | Fixed in a328eddc: one index for each launcher; test | — |
| A2 | The number of files is not limited: 100,000 replaced files took 236 s. Convergence: security + performance | Security, performance | Medium | security 3, performance 3 | for-author | — | Fixed in a328eddc: 5,000 files at most; test | — |
| A3 | At 1,000,000 bytes the slowest text took 20 to 30 s, not the 7 s the limit was chosen on. Convergence: fact-check + performance + security | Performance | Medium / Mostly accurate | fact-check 4 and 11, performance 2, security 5 | for-author | — | Fixed in a328eddc: 500,000 bytes, about 7 s; the documents say so | — |
| A4 | The full diff is made twice, once only to count it | Performance | Medium | performance 1 | for-author | — | Acknowledged | The one-pass form trusts `head` to read no further than it prints; the earlier build turned that down, because a cut could then go unreported. Research doc, "Design: a tree too large". Reopen if a review of ordinary memory takes over a second |
| A5 | The name of an empty folder is not shown, since git records only files. On main already | Security | Medium | security 4 | for-author | — | Fixed in d23f16e2: the guide's "What it cannot promise" says so | — |
| A6 | `guides/devcontainer-setup.md` still says memory lives in the project's volume | Accuracy | Stale / Minor | fact-check 38, api 6 | for-orchestrator-synthesis | — | Acknowledged | Outside the brief's paths. Follow-up in the research doc, "For the dev cycle", and in the ready marker |
| A7 | The comment above `mgit` named a command the launcher no longer runs; "only a process left in the container" left out a second launcher | Accuracy | Mostly accurate | fact-check 2, 5 | for-author | — | Fixed in a328eddc | — |
| A8 | Guide: `K` also keeps; the after-session line was not quoted | Accuracy | Mostly accurate / Minor | fact-check 30, 35, api 1, 2 | for-author | — | Fixed in d23f16e2 | — |
| A9 | Pre-mortem and research wording: `diff=x` has no test, encodings fail only as probed, the prior-decision grep, what the 200,000 bytes limit | Accuracy | Mostly accurate | fact-check 8, 18b, 21, 25b | for-author | — | Fixed in d23f16e2 | — |
| A10 | The discard ran one `chmod` for each locked folder: 20,000 took 32 s. On main already | Security | Medium | security 1 (pass 2) | for-author | — | Fixed in a024ab71: in batches; test | — |
| A11 | Folders were not counted: a million empty ones cost 28 s at each review, 85,000 with small files 40 s, and such a tree could be kept and then not restored in time. Convergence: security + performance | Security, performance | Medium | security 2, performance 2 and 3 (pass 2) | for-author | — | Fixed in a024ab71: they count toward the 5,000; test | — |
| A12 | The first draft of the R2 fix limited every git step, so a paused terminal would have ended an honest review. Never committed | Performance | Medium | performance 1 (pass 2) | for-author | — | Fixed in a024ab71: only `git add` is limited; the same test checks that | — |
| A13 | Wording: "ended launchers", the second changed test, "the shared index", the causes of "could not stage", status lines, "half of them" | Accuracy | Mostly accurate / Stale | fact-check r1 12, 14, 16, 18; r2 7, 19, 32; r3 8, 17, 32 (pass 2) | for-author | — | Fixed in a024ab71 and 96fb026b | — |
| A14 | The plan's line estimates differ from the result; the message of a328eddc says "old ones" for index files over an hour old | Accuracy | Mostly accurate | fact-check r2 16, 37 (pass 2) | for-orchestrator-synthesis | — | Acknowledged | An estimate stays as it was made, and a commit is not rewritten here. The research doc has the hour. Reopen if either is quoted elsewhere |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The guide explained half of the "too big" line | api 3 | Minor | for-author | — | Fixed in d23f16e2 |
| C2 | Three lines the review can end on had no entry in the guide | api 4 | Minor | for-author | — | Fixed in d23f16e2 |
| C3 | No Troubleshooting row led to the section | api 5 | Minor | for-author | — | Fixed in d23f16e2 |
| C4 | The store's path came without its overrides | api 7 | Informational | for-author | — | Fixed in d23f16e2 |
| C5 | The keep row used git's words | api 8 | Informational | for-author | — | Fixed in d23f16e2 |
| C6 | `update-ref` does not check the old value | security 6 | Informational | for-author | — | Acknowledged: whatever is lost from the history was shown, and the disk shows as a change next time |
| C7 | No test notices if `-eol` is dropped, since `-text` covers it | fact-check 19, 39 | Verified, with a note | for-author | — | Acknowledged: the brief names `eol`, and the word does no harm |
| C8 | `.GIT` is skipped in silence where git ignores case | security 3 (pass 2) | Low | for-author | — | Fixed in a024ab71; test |
| C9 | Guide: "did not finish" lacked the next step, "delete files" left out folders, "commit failed" was unclear, no row for a store that cannot be prepared, `.git` in any case | api 1 to 4, 6 (pass 2) | Minor | for-author | — | Fixed in 96fb026b |
| C10 | `CC_MEMORY_ANSWER` is in no guide | api 5 (pass 2) | Informational | for-orchestrator-synthesis | — | Acknowledged: it serves the tests; a guide entry would invite an exported `k` that keeps everything unasked |
| C11 | A keep no longer starts git's own cleanup | performance 5 (pass 2) | Informational | for-author | — | Acknowledged: about four small objects a keep; in the research doc |
| C12 | What a live process can plant between the checks and `git add` | security 5 (pass 2) | Informational | for-orchestrator-synthesis | — | Acknowledged: accepted in the brief; a FIFO now holds the review 30 s at most |

---

## ↩️ Considered Overrides

Scan: pre-filter, 120 of 1205 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A keep commits the tree object that was shown | ✅ Confirmed | `test/cc-memory.bats`, "keep commits what was shown"; mutants that restage or commit the index fail it | fact-check 1, 39 (executed), again by all three replicates of pass 2 | for-orchestrator-synthesis |
| A small change prints and does what it did | ✅ Confirmed | six runs compared with `cmp`, by two scripts written apart | fact-check 27 (executed) | for-orchestrator-synthesis |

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
| 1 | `devcontainer-config/cc-isolated.sh:900-913` | R1, R2, A1, A2, A3, A4, A11, C8 | distinct defects: each names its own mechanism and fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
