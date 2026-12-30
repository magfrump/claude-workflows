Commit: 1587a2d6
Fact-check runs: 1, 1, 3

# Code Review Rubric

**Scope:** `main...feat/priority-levels` (pass 1: full branch; pass 2: `69b09af0..b83da449`; pass 3, confirming: full branch at `1587a2d6`) | **Reviewed:** 2026-12-29 | **Status: ✅ PASSES** — ended on its last allowed pass, iteration 3, with its findings fixed; no pass read the fixes to 0 Must Fix, 5 Must Address and 6 Consider findings (A16-A20, C16-C21)

Delivery: the shared diff as one file each agent read whole. Agents: pass 1, 1 fact-check and 5 critics (security, performance, API consistency, architecture, tech debt); pass 2, 1 and 4 (no tech debt); pass 3, 3 fact-checks, the same 5 critics and 1 submitted-claims check. All followed installed skill files.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `--start` starts a brief the list reads as `unlisted`: a mistyped `brief: PATH` or `(Brief: PATH)`, a path stripped by the cycle or a deleted line loses the owner's no. Run and confirmed by three critics | Security, API, architecture | Medium / Inconsistent / Coupling; one tier up for convergence with executed evidence | security 3, API 2, architecture 1 | `scripts/build-loop.sh` dispatch; `scripts/lib/dev-cycle-read.sh` LEVELS_AWK | for-author | 2026-12-28 `feat/loop-spend-approval` (departed from: the list makes the check cheap) | ✅ Fixed: dispatch passes `unlisted` only with a `Q-NNN=go` on `Applied:`; a line with `brief:`, the briefs folder or a dated brief name in another form is malformed; no sorted line loses its path |
| R2 | Steps 7, 8 and 10 contradict each other: read literally, no level 1 brief starts, and step 8's "the list decides" is denied by steps 7 and 10 | Skill text | Incorrect (medium) / Inconsistent / Coupling; one tier up for convergence with an Incorrect verdict | Fact-check 33, API 1, architecture 3 | `skills/dev-cycle/SKILL.md` steps 7, 8, 10 | for-author | — | ✅ Fixed: a brief with a go entry keeps the question route, any other starts on the list's `go` |
| R3 | An item with an empty title gets under level 1 with no `--sorted` | Security, API | Low / Inconsistent; one tier up for convergence with executed evidence | security 4, API 3 | `scripts/lib/dev-cycle-read.sh` LEVELS_AWK | for-author | — | ✅ Fixed: an empty title is malformed |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The cycle can move a level 3 brief's path onto a level 1 line that had none, and it reads `go` | Security | Medium | security 1 | for-author | — | ✅ Fixed: refused, with a test | — |
| A2 | `--sorted TITLE` names no level, so "Zeta to 3" could land under 1, and it excused a deletion | Security, API | Medium | security 2, API 8, fact-check 18 | for-author | 2026-10-12 `feat/build-loop-u3c` (`--answered` is the caller's own claim) | ✅ Fixed: `--sorted LEVEL:TITLE`; a deletion is never excused | — |
| A3 | A brief from before the list has no route for a substantial surprise | Architecture, API | Coupling / Inconsistent | architecture 2, API 4 | for-author | — | ✅ Fixed: it keeps `reapprove-` entries and counts in the queue | — |
| A4 | `no new` means both "the owner took it back" and "the cycle sent it back" | Architecture | Coupling | architecture 4 | for-author | — | ✅ Fixed: `new` and `unlisted` start nothing, and a finished branch gets a merge entry either way | — |
| A5 | A failed health check's fix brief has two routes | API | Inconsistent / Mostly accurate | API 5, fact-check 32 | for-author | — | ✅ Fixed: step 10 states it once | — |
| A6 | `--check-level` prints fields before its argument, unlike its siblings | API | Inconsistent | API 6 | for-author | — | ✅ Fixed: `go BRIEF N`, `no BRIEF LEVEL`, full paths in `all` | — |
| A7 | Four lists of the cycle's own files, the loop prompt's included, lack the new file; the `--land-cycle` header lacks `--sorted`; the parallel-sessions guide knows no list | Docs | Stale | fact-check 16, 19, 20, 22, 23, 28; API 7; tech debt 4 | for-author | — | ✅ Fixed | — |
| A8 | The final message would print all 109 unsorted lines (about 23 KB) every iteration until sorted | Performance | Medium | performance 1, tech debt 5 | for-author | — | ✅ Fixed: past 20, only the new ones and those suggested 1, then a count and the path | — |
| A9 | Loose sentences in the research doc and the plan | Docs | Mostly accurate | fact-check 1, 5, 6, 7, 11 | for-author | — | ✅ Fixed | — |
| A10 | Pass 2: a held brief named without `Brief:` (`See 2026-10-01-y`) reads `unlisted`, and starts on an old go; the reader's comment claimed otherwise | Security | Medium / Incorrect (comment) | security 1, fact-check 1, 11 | for-author | — | ✅ Fixed: a dated name in another form is malformed; the comment says what is caught | — |
| A11 | Pass 2: the cycle can delete the line of an open brief, or put an existing brief on a line already under 1, and it starts | Security, architecture | Medium / Coupling | security 2, architecture 1 | for-author | — | ✅ Fixed: both refused, with tests | — |
| A12 | Pass 2: a brief written by hand gets neither a question nor a line, so the owner is never asked | Architecture, API | Coupling / Inconsistent | architecture 2, API 3 | for-author | — | ✅ Fixed: it gets a line under New | — |
| A13 | Pass 2: step 7 would ask the owner about each level 2 or 3 brief | API | Inconsistent | API 1 | for-author | — | ✅ Fixed: it asks only when a finished branch is held | — |
| A14 | Pass 2: `taken back: STEM` counted the cycle's own moves, which skews the measure | API | Inconsistent | API 2 | for-author | — | ✅ Fixed | — |
| A15 | Pass 2: loose sentences on riders, the how-to's reason, the usage lines and `all`'s path | Docs | Mostly accurate | fact-check 5b, 6, 12, 14; API 5, 6; security 4 | for-author | — | ✅ Fixed | — |
| A16 | Pass 3: under New the cycle could take a held brief's path off its line, or delete the line, and the brief starts on an old go | Security | Medium | security 1 | for-author | — | ✅ Fixed: after the last pass, not re-read; refused under every heading, with tests | — |
| A17 | Pass 3: a mistyped but well-formed brief path loses the owner's hold silently | Security | Medium | security 2 | for-author | — | ✅ Fixed: after the last pass, not re-read; an unlisted brief reads `skip` while the list names a brief that is not there, with a test | — |
| A18 | Pass 3: `dispatch` read a go from a fenced `Applied:` line, past the lib's one brief reader | Security, architecture | Low / Minor; one tier up for convergence with executed evidence | security 3, architecture 1, tech debt 1 | for-author | — | ✅ Fixed: after the last pass, not re-read; `brief_fields` reads `Applied:`, with tests | — |
| A19 | Pass 3: the skill gave no safe way to pass a title with quotes or backticks to `--sorted` | API | Inconsistent | API 1 | for-author | — | ✅ Fixed: after the last pass, not re-read; read from a quoted heredoc | — |
| A20 | Pass 3: wording: the how-to on notes and New, the queue sentence for the settings file, `closed/` briefs, two reader comments, when a done line comes out, which step writes `taken back`, the plan's status | Docs | Incorrect (doc) / Stale / Mostly accurate | fact-check 1, 2, 8, 9, 12, 17, 24, 25, 29, 34 | for-author | — | ✅ Fixed: after the last pass, not re-read | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A rider Idea under 3 or Dropped can still ride inside a brief, and its line is left behind | tech debt 1 | Medium | for-author | — | ✅ Fixed |
| C2 | A struck or commented-out level 1 line reads `go` | security 5 | Low | for-author | — | ✅ Fixed |
| C3 | An item above the first heading is ignored silently | API 10 | Minor | for-author | — | ✅ Fixed where it names a brief |
| C4 | Two headers and one `skip` text leave out the new behaviour | API 9, 11 | Minor | for-author | — | ✅ Fixed |
| C5 | A go taken back stops a start in code, but a merge only in prose | architecture 5 | Minor | for-orchestrator-synthesis | 2026-12-29 `fix/later-no-stops-build` (inherited) | Deferred |
| C6 | Owner and cycle both edit the end of New; a conflict there stops the iteration | architecture 6 | Minor | for-author | — | Deferred |
| C7 | `levels_kept` interprets the reader's failure words again and prints a raw code | architecture 7, tech debt 7 | Minor | for-author | — | Deferred |
| C8 | No script compares list titles with the roadmap's | architecture 8, tech debt 2 | Informational | for-orchestrator-synthesis | — | Deferred (the skill now says a listed item keeps its title) |
| C9 | The how-to text lives only in the research doc | tech debt 6 | Low | for-orchestrator-synthesis | — | Deferred |
| C11 | Pass 2: `dispatch` read any go on `Applied:`, a later hold or drop included; it never reads the question itself | security 3, architecture 3 | Low | for-author | — | ✅ Fixed: the last answer counts; the rest is stated in the header and the research doc |
| C12 | Pass 2: the levels `--sorted` takes, `held: STEM (2)`, the fix brief's place, the guide on `reapprove-`, a rider that loses its sorted line, the first message's 109 lines | API 4, 7, 8; architecture 4, 5; performance 1 | Minor | for-author | — | ✅ Fixed |
| C13 | Pass 2: `[ ]` or "NOT YET" on a level 1 line still reads `go` | security 5 | Informational | for-author | — | ✅ Fixed in the how-to: a note does not hold an item |
| C14 | Pass 2: `--sorted 1:TITLE` lands a new line whose text the owner may not have seen | security 6 | Informational | for-author | — | ✅ Fixed: the final message quotes it whole |
| C15 | Pass 2: b83da449's message says "in another form" and "can no longer move", both wider than its code; the override row on rubric C10 says 29 ms where 12 was measured | fact-check 3b, 16 | Mostly accurate | for-author | — | Won't-Fix |
| C16 | Pass 3: `dispatch` listed the answers that refuse, so an unknown one would start | architecture 2 | Minor | for-author | — | ✅ Fixed |
| C17 | Pass 3: `--sorted '1:**Title**'` never matches | API 2 | Minor | for-author | — | ✅ Fixed in step 9's text |
| C18 | Pass 3: the end-of-iteration rules did not know the list | API 3 | Minor | for-author | — | ✅ Fixed |
| C19 | Pass 3: two lines with one title stop every start; the how-to did not say so | API 4 | Informational | for-author | — | ✅ Fixed |
| C20 | Pass 3: a line reworded under 2 or 3 may be moved to 1 by title, unread | security 4 | Informational | for-author | — | ✅ Fixed: the final message quotes each line put under 1 |
| C21 | Pass 3: a returned rider did not get its line back | tech debt 3 | Low | for-author | — | ✅ Fixed |
| C22 | Pass 3: `levels_kept` reads a fenced `Status: open` as open (it refuses, the safe side) | architecture 1 | Minor | for-author | — | Deferred |
| C23 | Pass 3: the go rule stands in steps 7, 8 and 10, and the cycle's own files are listed in four places | tech debt 2, 4 | Medium / Low | for-orchestrator-synthesis | — | Deferred |
| C24 | Pass 3: a git read per removed line that names a brief; `--check-level all` prints every level | performance 1, 2 | Informational | for-author | — | Won't-Fix |
| C25 | Pass 3: 69220125's message says no open brief's line can go (true outside New then, everywhere now), and 1587a2d6's says 381 lines for 382 | fact-check 35, 36 | Mostly accurate | for-author | — | Won't-Fix |
| C10 | `--check-level` parses the list once per brief (about 29 ms each) | performance 2 | Informational | for-author | — | Won't-Fix |

---

## ↩️ Considered Overrides

Scan: pre-filter, 571 of 1234 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/loop-spend-approval` / 2026-12-28 | `build-loop.sh --start` does not check the go | 🟢 → Won't-Fix | S1: honest slips only | Departed from where a list exists (R1): the check is one reader call. |
| `fix/later-no-stops-build` / 2026-12-29 | No script enforces the go check on `--merge` and `--prompt` | 🟡 → Defer | out of that brief's scope | Half done here (`--start`, `--prompt`); the merge half inherited (C5). |
| `feat/build-loop-u3c` / 2026-10-12 | `--answered` is the orchestrator's own claim | 🟢 → Defer | catches slips, not hostility | Not applicable to the level: naming it closes an honest slip (A2). |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| `--start` and `--prompt` refuse a brief whose well-formed line stands under 3 | ✅ Confirmed | `scripts/build-loop.sh` dispatch, "holds it under"; fact-check claim 39 (executed at 1587a2d6) | security-reviewer | for-orchestrator-synthesis |
| `--land-cycle` refuses when the owner moved an item to 3 on main while the cycle put it under 1 | ✅ Confirmed | fact-check claim 41 (executed at 1587a2d6) | security-reviewer | for-orchestrator-synthesis |
| `--sorted 1:TITLE` does not excuse a changed text on a line already under 1 | ✅ Confirmed | `scripts/build-loop.sh` LEVELS_DIFF_AWK, "changed its text under 1"; fact-check claim 42 (executed) | security-reviewer | for-orchestrator-synthesis |
| A build branch that changes the list is refused through `writable` alone | ✅ Confirmed | `scripts/lib/dev-cycle-read.sh` writable; fact-check claim 47 (executed) | architecture-review | for-orchestrator-synthesis |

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
| 1 | `scripts/build-loop.sh` dispatch and LEVELS_DIFF_AWK | security 1, 3; API 2; architecture 1, 5 | composed → R1 (a lost no starts a build) and C5 (it also lets a merge go) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note. 🟢 items are optional.
