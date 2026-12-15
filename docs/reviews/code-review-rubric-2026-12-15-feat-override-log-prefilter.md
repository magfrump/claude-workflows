Commit: aa3530c3
Loop-pass short-circuit: used at 7f10210e
Fact-check runs: 1, 1, 3, 3, 3
# Code Review Rubric

**Scope:** pass 5 (iteration 5 of 5, final confirming pass, no `--loop-pass`): full branch `refs/heads/main...aa3530c3`, the 8 files under review plus commit messages (earlier passes' review reports are context only); fact-check k=3, full core panel plus tech-debt-triage | **Reviewed:** 2026-12-15 | **Status: 🟡 CONDITIONAL PASS** — 1 amber item (A1) Deferred by the owner (Q-484 [2], merge now); **Cap decision: escalate**, answered (below)

## ⤴️ Carried forward

From `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md`:

| Prior ID | Tier | Now | Reason |
|---|---|---|---|
| R6 | 🔴 | R6 | reviewed here; Fixed |

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R6 | The diff was split with `str.splitlines()` in text mode, so a form feed or stray `\r` inside a changed line split it and the rest was skipped with exit 0 (H2) | Correctness | High | Fact-check (carried from 2026-12-14) | `scripts/override-log-prefilter.py:62-71`, `:80` | for-author | — | Fixed: 36a87982; this pass verified it at k=3 (merged report cluster V-diff: \f, \v, \x1c-\x1e, U+0085, U+2028/9, lone \r, CRLF, NUL, invalid UTF-8 all keep their rows; submitted claim 11, executed) and removing either part of the fix fails the golden test |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Log side still loses read input with exit 0: `read_rows` skips every line after the header that starts `\|---` (`scripts/override-log-prefilter.py:139`, `elif line.strip() and not line.startswith("\|---"):`) and splits the log with `splitlines()` (`:126`), so a stray `\|---` line, or a row tail after an in-row U+2028, \x1c, \f or \r that starts `\|---`, is unread while the run prints `0 of 1 rows` and `# no row reaches this diff by any rule`; the header's "Unread input is never 'no rows'" (`:28`) is contradicted (H2). An in-row separator at a row's end also shifts every later `L<n>` by one. Today's log holds none of these | Correctness (H2) | Medium (security), Mostly accurate (fact-check), Minor (api-consistency), Medium (tech-debt TD1) | Security F1 + Fact-check claim 1 + API-consistency F1 + tech-debt TD1 (convergent; Executable-defect channel: reproduced by four agents' probes) | for-author | — | Deferred | The owner chose to merge with A1 deferred (Q-484 [2]); override-log row 2026-12-15 (rubric A1) holds the fix and its revisit trigger: when the follow-up unit the cycle briefs is dispatched, or at once if a log line after the header starts `\|---`. Fix: split the log on `\n` (strip one trailing `\r`) and accept `\|---` only on the line directly after the header, plus a bats refusal case (about 4 lines). Not fixed here because the owner's five-iteration bound is spent (see the cap decision below); the build loop's blocked marker asks the owner to choose a sixth iteration, a follow-up unit or merge with the gap. |
| A2 | `skills/code-review/SKILL.md:73` "Scan ... (through its pre-filter script)" omits Step 3.5's full-read fallback, which the Important Reminders bullet names | Documentation | Mostly accurate | Fact-check claim 4 (r1 only) | for-author | — | Deferred | Step 3.5 (`:173`), two lines below, states the fallback, so no reader acts on the parenthesis alone; revisit when Step 3.5 is next edited (A1's fix, if the owner grants it, is that edit). |
| A3 | Research doc `:65` said any non-dated line in the entries section exits 2; blank, non-table lines above the header and `\|---` lines are skipped | Documentation | Mostly accurate | Fact-check claim 2 (r1 only) | for-author | — | Fixed | In the commit that adds this rubric: the line now states the exits and names A1's gap; `:97` names it too. |
| A4 | Research doc's `Failure-pattern skip:` line omitted R6's shape (a form feed or stray `\r` splitting a changed line) | Documentation | Mostly accurate | Fact-check claim 3 (r1, r2) | for-author | — | Fixed | In the commit that adds this rubric. |
| A5 | Research doc `:58`, `:108`: rows whose only path is their PR ref are also reached by `subsystem` (a PR ref such as `docs/relax-referenced-prose-stops` whose dirname is a changed file's directory) | Documentation | Mostly accurate | Fact-check claim 5 (r3 only) | for-author | — | Fixed | In the commit that adds this rubric; the omission only understated reach. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `--text` makes a binary file's bytes changed lines: a 50 MB binary took 21.1 s against 0.18 s before 1ed1641f; about 280 MB would reach the 120 s timeout, which falls back to the full read | performance-reviewer | Low | for-author | — | Deferred: override-log row 2026-12-15 (revisit trigger in the row) |
| C2 | `Scan: full read (...)` has no defined content for a crash or a timeout, and the chat deliverable has no `Scan:` line | api-consistency-reviewer | Informational | for-author | C13 of 2026-12-14 (Deferred) | Deferred: override-log row 2026-12-15, with C13's contract test |
| C3 | Three 2026-12-14 override-log rows misstate a detail: C13's `rubric.md:118` (`:120`), C14's "about 1,500 commits" (4,845), C16's attribution of "45 s for 520 idents" to commit 3a725bde | Fact-check claims 6-8 | Low | for-author | — | Won't-Fix: the log is append-only; override-log row 2026-12-15 is the correction |
| C4 | `diff_facts` rebuilds file boundaries from patch headers with three state flags, the source of R1-R6 | tech-debt-triage TD2 | Low | for-author | — | Deferred: override-log row 2026-12-15 (revisit at the next diff-side exit-0 shape) |
| C5 | The summary line prints before the rows, so an encoding crash exits 1 after a valid summary line | security-reviewer F2, tech-debt-triage TD5 | Informational | for-orchestrator-synthesis | — | Won't-Fix: Step 3.5 falls back on any non-zero exit; override-log row 2026-12-15 |
| C6 | `mention` input and bare-name tokens keep output at a median of about 10-26% of the log; the recall cases list is uncommitted | tech-debt-triage TD3 | Medium (advisory) | for-author | A11, C8, C6 of 2026-12-14 (Deferred) | Deferred: existing override-log rows 2026-12-14 |
| C7 | The `Scan:` line has no contract test | tech-debt-triage TD4 | Low | for-author | C13 of 2026-12-14 (Deferred) | Deferred: existing override-log row 2026-12-14 |

---

## ↩️ Considered Overrides

Scan: pre-filter, 369 of 1068 rows

(Run from this branch's script by hand, `--range refs/heads/main...HEAD --branch feat/override-log-prefilter`: the installed copy is not in an image yet, and the installed skill still reads in full. Tags: 276 mention, 165 subsystem, 54 path, 12 branch, 9 ident, 3 commit, 3 nopath.)

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/override-log-prefilter` / 2026-12-14 (log lines 1136-1147, 12 rows) | A5, A16 (old commit messages), A11, C8 (`mention` and bare-name reach), C4, C6, C9, C12, C13, C14, C15, C16 | Accepted-immutable / Defer / Won't-Fix | per row | Inherited: no critic re-raised them; C13 and C6/C8/A11 reappear as C2, C6, C7 above under their existing rows; the facts of C13, C14 and C16 rows are corrected by C3. |
| `review/q087` / 2026-09-28 (log line 101) | Step 3.5 does not say whether a struck override-log row still matches | 🟢 Consider → Defer | pre-existing gap | Inherited: the pre-filter prints struck rows like any other. |
| `fix/q160-iteration-cap` / 2026-10-15 (log line 876) | Step 1a's count leaves out `docs/` | 🟡 → Won't-Fix | size-gate design | Inherited: this pass's fixes are under `docs/` and move no loaded content there. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| R6's diff-side split keeps a changed line whole for U+2028, \x1c, U+0085, \v | ✅ Confirmed | `scripts/override-log-prefilter.py:80` — `for line in diff_text.split("\n"):`; pre-fix 1ed1641f found 0 of 2 rows in all four cases, aa3530c3 all | Submitted claim 11 (executed) | for-orchestrator-synthesis |
| `--range` reaches git only as one argv element, a leading `-` is refused, `--` follows it | ✅ Confirmed | `scripts/override-log-prefilter.py:185` — `if args.rng.startswith("-") or ".." not in args.rng:`; logging `git` shim on PATH | Submitted claim 12 (executed) | for-orchestrator-synthesis |
| With the installed copy missing (today), the Step 3.5 command exits non-zero with empty stdout, so Step 3.5 reads in full | ✅ Confirmed | `skills/code-review/SKILL.md:173` — "when the script exits non-zero"; exact command exits 2 | Submitted claim 13 (executed) | for-orchestrator-synthesis |
| The script never writes the log | ✅ Confirmed | `scripts/override-log-prefilter.py:125` — `with open(log_path, encoding="utf-8") as fh:`; hash and mtime unchanged; runs from a read-only copy | Submitted claim 14 (executed) | for-orchestrator-synthesis |
| Each parser fix (R3-R6) is pinned by the golden test | ✅ Confirmed | mutation runs: text mode, `splitlines()`, no `--text`, headers parsed anywhere, no fixed prefixes each fail `golden` (all three replicates) | Fact-check cluster V-tests (executed) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied. (Contextual: tech-debt-triage ran, the diff being over 500 lines; test-strategy, dependency-upgrade, ui-visual-review and architecture-review did not match.)

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/override-log-prefilter.py:123-146` | fact-check claim 1, security F1, api-consistency F1, tech-debt TD1 | distinct defects: not composed; every fragment states the full mechanism and fix, so they are one convergent finding, A1 |

---

## Cap decision: escalate

The owner's answer to the last escalation (Q-463 [1]) granted a bound of five iterations: fix the leftover doc wording, then a final review that also covers R6's fix, and merge if clean. This was iteration 5. R6's fix holds, and no red is open, but the pass found one more exit-0 loss of read input, now on the log side (A1, H2 in `docs/constraints.md`). With the bound spent, no fix is made to the script here. The decision is `escalate`; the build loop's blocked marker carried the question.

**Owner's answer (Q-484 [2]):** merge now with A1 deferred; the dev cycle writes a brief for the fix. A1 is `Deferred` above, with its override-log row.

### Iterations (5 completed; bound 5)

1 (loop pass, 7f10210e): R1, R2. 2 (loop pass, 437f11fe): R3. 3 (final, 3a725bde): R4, R5. 4 (final, 1ed1641f): R6. 5 (final, aa3530c3): no red; A1.

### Remaining Must Fix

None.

### Remaining Must Address

A1 (log-side `|---` skip and `splitlines()`). A2 is Deferred with a revisit trigger; A3-A5 are fixed in this rubric's commit (research doc wording only).

### Convergence diagnosis (one sentence)

The diff-side parse has converged (about 18 shapes probed, none lost), and the one remaining gap is the log reader's copy of the pattern R6 removed from the diff side.

### Recommended action (ship-with-issues / split-PR / pause for redesign)

One more iteration limited to A1 (about four lines and a bats case) and a confirming pass, since H2 is a hard constraint; shipping with A1 deferred to a follow-up unit is the alternative, as no current log line triggers it.
