Commit: 437f11fe
Loop-pass short-circuit: used at 7f10210e
Fact-check runs: 1, 1
# Code Review Rubric

**Scope:** pass 2: `7f10210e..437f11fe` fact-check (loop-pass range; earlier branch commits context only), critics on the whole branch `ec055635...437f11fe` since pass 1 skipped them (`--loop-pass`, short-circuit already used, so the full panel ran with amber collected) | **Reviewed:** 2026-12-14 | **Status: 🔴 DOES NOT PASS** at 437f11fe — 1 red item; fixed in 5789b3ff and the pass-2 perf commit, to be confirmed by the final pass

Pass 1 (`ec055635...7f10210e`): R1, R2, A1-A5, C1-C6 below.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `nopath` is documented as "names no file" but tests "no path-like token anywhere", and the PR-ref cell (`review/q086`) is one, so 408 rows that name no file outside their branch are dropped with exit 0 (fact-check claim 23) | Correctness | High | Fact-check (Incorrect) | `scripts/override-log-prefilter.py:27`, `:158`, `:172-173` | for-author | — | Fixed: the rule now says what it does, the header, SKILL.md Step 3.5 and the research doc name the gap, and printing those rows is filed as an open question (research doc, last section) |
| R2 | Changed paths were read only from `---`/`+++` lines starting `a/` or `b/`, so binary files, pure renames, mode-only changes and quoted names were never "changed paths"; a row naming a changed binary file was dropped with exit 0 (fact-check claims 17, 25) | Correctness | High | Fact-check (Incorrect) | `scripts/override-log-prefilter.py:91-97` | for-author | — | Fixed: paths come from `git diff --name-only -z --no-renames`; new bats case "binary files and both sides of a rename count as changed paths" fails on 7f10210e and passes after |
| R3 | Pass 1's R2 fix took changed paths from `--name-only`, so the `+++` parse no longer fails loudly: under `diff.noprefix=true` the `ident` rule went empty and a row reached only by `ident` was dropped with exit 0 (pass-2 fact-check, Incorrect on "unread input is never 'no rows'") | Correctness | High | Fact-check (Incorrect) | `scripts/override-log-prefilter.py:197` | for-author | — | Fixed in 5789b3ff: content diff passes `--src-prefix=a/ --dst-prefix=b/ --no-textconv`; the golden test runs under `diff.noprefix=true` (fails on 437f11fe) |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `ident` described as "a function the diff defines or edits"; an edit near a function's top gets the previous function's hunk header (claim 20) | Documentation | Medium | Fact-check (Incorrect) | for-author | — | Fixed | Script header, SKILL.md and research doc now say "defined on a changed line or named by a hunk header (git's nearest definition above)". |
| A2 | SKILL.md Step 3.5 "It drops only rows none of these reach" listed rules the script did not keep (claim 29) | Documentation | Medium | Fact-check (Incorrect) | for-author | — | Fixed | Rewritten to name the rules as built and the rows they cannot reach. |
| A3 | Research doc counts: "three rows name no file", "16 rows ... escaped `\|`" (11 escaped, 5 bare), "`scripts/build-loop.sh`: 202 rows name it" (claims 4b, 4c, 13a) | Documentation | Low | Fact-check (Incorrect) | for-author | — | Fixed | Corrected in the research doc. |
| A4 | Research doc cites a bats case name 7f10210e merged away, and its "this branch" measurement row is from b94b69ca (claims 5, 12) | Documentation | Low | Fact-check (Stale) | for-author | — | Fixed | Case name and row updated (326 rows, 162,531 bytes at 7f10210e). |
| A5 | Commit b94b69ca's message repeats the rule descriptions refuted in R1, A1 (claim 41) | Documentation | Low | Fact-check (Incorrect) | for-author | — | Accepted-immutable | The commit cannot be edited without moving the branch below its tip; this row is the record (the log is not appended on a loop branch by this unit), and the fix commit's message and the corrected texts carry the right descriptions. |
| A6 | A dated row above the `\| Date \|` header was skipped and counted as no row: "1 of 1 rows", exit 0 | Correctness | Medium | Security (Medium) | for-author | — | Fixed | 5789b3ff refuses it (exit 2) with a bats case. |
| A7 | Step 3.5 ran the reviewed branch's own `scripts/` copy, so a branch editing the filter chose its own overrides (H1, constraints doc), and the path exists in no other repo | Security / API | Medium | Security (Medium) + API (Inconsistent, High) | for-author | — | Fixed | 5789b3ff calls `~/.claude/scripts/override-log-prefilter.py` (the root-owned image copy). Until an image ships it, the missing file exits non-zero and the skill reads in full. |
| A8 | The fallback depended on the exit code alone; a pipe or dropped stderr hides it | Security | Informational | Security | for-author | — | Fixed | Step 3.5 also requires the summary as the first line and says not to pipe or drop stderr. |
| A9 | The rubric golden fixture lacked the new `Scan:` line | API | High | API (Inconsistent) | for-author | — | Fixed | `test/skills/code-review/rubric-current-format.md` carries it. |
| A10 | `ident` built one regex per (row, ident): past Python's 512-pattern cache, 520 idents took 45 s and an 8,000-ident diff timed out | Performance | Medium | Performance (Medium) | for-author | — | Fixed | One `[\w-]+` token set per row, the same match; a `scripts/` directory move now finishes in seconds. |
| A11 | `mention` reads paths from docs/working research docs, briefs and questions.md; excluding them would cut the median output from 25.6% to 6.7% | Performance | Medium | Performance (Medium) | for-author | — | Deferred | Cuts recall-relevant rows; needs the recall check re-run, so it is a follow-up (research doc, Gotchas). |
| A12 | Pass-2 doc fixes: hunk-header wording, 405 not 408 PR-ref-only rows (158 KB), 259 not 202 `path` rows, "mostly fact-check rows", `mention` also reaches those rows, the Failure-pattern skip line, a one-revision range not refused, SKILL.md `<rule>` vs `<rules>` | Documentation | Low | Fact-check (Incorrect/Mostly accurate), API (Minor) | for-author | — | Fixed | 5789b3ff; a range without `..` is now refused with a bats case. |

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
| C7 | `--no-renames` on the content diff made a moved file's lines changed lines | Performance (Low) | Low | for-author | — | Fixed: the content diff uses `-M`; changed paths keep `--no-renames` |
| C8 | Bare file names (`SKILL.md`, `install.sh`) and `docs/` tokens print a floor of about 17 rows | Performance (Low) | Low | for-author | — | Deferred with A11 (needs the recall check) |
| C9 | Exit codes reversed against `canon-instance.py`; no `--repo` flag; rule tags not named after Step 3.5's rules | API (Informational/Minor) | Low | for-author | — | Won't-Fix: Step 3.5 checks only for non-zero, the script runs from the repository root, and the header maps tags to rules; the unit is at its 400-line cap |
| C10 | `--help` printed one line with the placeholder `RNG` | API (Minor) | Low | for-author | — | Fixed |
| C11 | `git diff` ran textconv commands from checkout config | Security (Informational, S1) | Low | for-author | — | Fixed: `--no-textconv` |

---

## ↩️ Considered Overrides

Scan: pre-filter, 326 of 1052 rows (this branch's own script, run by hand; the installed skill still says full read)

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `review/q087` / 2026-09-28 (log line 101) | Step 3.5 does not say whether a struck override-log row still matches | 🟢 Consider → Defer | pre-existing gap | Inherited: the pre-filter prints struck rows like any other, so this unit neither closes nor widens it. |
| `fix/q160-iteration-cap` / 2026-10-15 (log line 876) | Step 1a's count leaves out `docs/`, so content moved there lowers the count | 🟡 → recorded | size-gate design | Inherited: this unit's research doc is under `docs/` and outside the count; no loaded content moved there. |

---

## ⏭️ Skipped Core Critics

Pass 1 skipped all three (loop-pass short-circuit on R1, R2). Pass 2 ran all three; none skipped. No contextual critic matched (tests changed with the source; under 10 files and 500 lines; no manifest, UI or module-structure change).

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

## ✅ Confirmed Good

None claimed on a loop pass.
