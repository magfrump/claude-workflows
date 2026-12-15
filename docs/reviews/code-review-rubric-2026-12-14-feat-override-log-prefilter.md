Commit: 7f10210e
Loop-pass short-circuit: used at 7f10210e
Fact-check runs: 1
# Code Review Rubric

**Scope:** `ec055635...7f10210e` (full branch, first loop pass, `--loop-pass`) | **Reviewed:** 2026-12-14 | **Status: 🔴 DOES NOT PASS** — 2 red item(s) unresolved at review; fixed in the pass-1 fix commit, to be confirmed by the next pass

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `nopath` is documented as "names no file" but tests "no path-like token anywhere", and the PR-ref cell (`review/q086`) is one, so 408 rows that name no file outside their branch are dropped with exit 0 (fact-check claim 23) | Correctness | High | Fact-check (Incorrect) | `scripts/override-log-prefilter.py:27`, `:158`, `:172-173` | for-author | — | Fixed: the rule now says what it does, the header, SKILL.md Step 3.5 and the research doc name the gap, and printing those rows is filed as an open question (research doc, last section) |
| R2 | Changed paths were read only from `---`/`+++` lines starting `a/` or `b/`, so binary files, pure renames, mode-only changes and quoted names were never "changed paths"; a row naming a changed binary file was dropped with exit 0 (fact-check claims 17, 25) | Correctness | High | Fact-check (Incorrect) | `scripts/override-log-prefilter.py:91-97` | for-author | — | Fixed: paths come from `git diff --name-only -z --no-renames`; new bats case "binary files and both sides of a rename count as changed paths" fails on 7f10210e and passes after |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `ident` described as "a function the diff defines or edits"; an edit near a function's top gets the previous function's hunk header (claim 20) | Documentation | Medium | Fact-check (Incorrect) | for-author | — | Fixed | Script header, SKILL.md and research doc now say "defined on a changed line or named by a hunk header (git's nearest definition above)". |
| A2 | SKILL.md Step 3.5 "It drops only rows none of these reach" listed rules the script did not keep (claim 29) | Documentation | Medium | Fact-check (Incorrect) | for-author | — | Fixed | Rewritten to name the rules as built and the rows they cannot reach. |
| A3 | Research doc counts: "three rows name no file", "16 rows ... escaped `\|`" (11 escaped, 5 bare), "`scripts/build-loop.sh`: 202 rows name it" (claims 4b, 4c, 13a) | Documentation | Low | Fact-check (Incorrect) | for-author | — | Fixed | Corrected in the research doc. |
| A4 | Research doc cites a bats case name 7f10210e merged away, and its "this branch" measurement row is from b94b69ca (claims 5, 12) | Documentation | Low | Fact-check (Stale) | for-author | — | Fixed | Case name and row updated (326 rows, 162,531 bytes at 7f10210e). |
| A5 | Commit b94b69ca's message repeats the rule descriptions refuted in R1, A1 (claim 41) | Documentation | Low | Fact-check (Incorrect) | for-author | — | Accepted-immutable | The commit cannot be edited without moving the branch below its tip; this row is the record (the log is not appended on a loop branch by this unit), and the fix commit's message and the corrected texts carry the right descriptions. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Roadmap has eight token-saving Ideas, not seven (claim 2) | Fact-check (Mostly accurate) | Low | for-author | — | Fixed |
| C2 | Only files directly in the record directories are left out of `subsystem`; deeper folders count, which only adds rows (claim 18) | Fact-check (Mostly accurate) | Low | for-author | — | Fixed (documented) |
| C3 | `--help` exit 0 and an unexpected error's exit 1 were undocumented (claim 24) | Fact-check (Mostly accurate) | Low | for-author | — | Fixed (documented) |
| C4 | `references/override-log.md` "MUST read the log" does not mention the pre-filter (claim 33) | Fact-check (Mostly accurate) | Low | for-author | — | Won't-Fix: the pre-filtered read is a read of the log, and SKILL.md Step 3.5 owns the procedure |
| C5 | bats header "only python3 and git run" and the `refuses()` comment "one stderr line" (claims 34, 36) | Fact-check (Mostly accurate) | Low | for-author | — | Fixed |
| C6 | The recall-check numbers rest on a cases list in the session scratchpad, not committed (claims 8, 9b, Unverifiable) | Fact-check (Unverifiable) | Low | for-author | — | Open: the doc names the merges and citations so the check can be redone |

---

## ↩️ Considered Overrides

Scan: pre-filter, 326 of 1052 rows (this branch's own script, run by hand; the installed skill still says full read)

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `review/q087` / 2026-09-28 (log line 101) | Step 3.5 does not say whether a struck override-log row still matches | 🟢 Consider → Defer | pre-existing gap | Inherited: the pre-filter prints struck rows like any other, so this unit neither closes nor widens it. |
| `fix/q160-iteration-cap` / 2026-10-15 (log line 876) | Step 1a's count leaves out `docs/`, so content moved there lowers the count | 🟡 → recorded | size-gate design | Inherited: this unit's research doc is under `docs/` and outside the count; no loaded content moved there. |

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | loop-pass short-circuit (behavioral red confirmed) | R1, R2 at fact-check; no enforcement file in the diff |
| performance-reviewer | loop-pass short-circuit (behavioral red confirmed) | R1, R2 at fact-check |
| api-consistency-reviewer | loop-pass short-circuit (behavioral red confirmed) | R1, R2 at fact-check |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

## ✅ Confirmed Good

None claimed on a loop pass.
