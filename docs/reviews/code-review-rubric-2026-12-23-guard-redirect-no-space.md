Commit: be3cc29e
Fact-check runs: 1

# Code Review Rubric

**Scope:** `fix/guard-redirect-no-space`, full branch against main | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 (`--loop-pass`, full branch at be3cc29e, 1 fact-check run, security and performance critics): 0 red, 7 amber, 6 green. No finding is about a stop that was lost or a new way through: every amber is about wording, except A1, a gap main has too.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The guard does not take some ordinary edits for writes: a Python heredoc, `perl -i -pe`, `sed --in-place`, `sed 's/a;/b/' -i`, `patch` (`hooks/guard-trusted-writes.py`, `WRITE_PRIMITIVE`). In a marked session they change a bare `CLAUDE.md` with no question. Main has the same gap | Security | Medium | security-reviewer 1 (executed) | for-orchestrator-synthesis | `answers-2026-09-20` A8, Defer | Deferred | The pattern also feeds the hard rules, which the brief leaves out. `TODO(A8)` lists the forms now, and the research doc's "For the dev cycle" item 2 asks for the unit, with what to measure first. |
| A2 | The guard header's list of what still writes the file left out a name quoted by a backtick or `q(...)` in an inline `node` or `perl`, gave `$!` without "bash only", and had no example of a name the text does not hold whole. Convergence: fact-check + security | Documentation | Mostly Accurate; Informational | Fact-check 9, 25; security-reviewer 2 | for-author | — | ✅ Fixed | The list now says "among them". |
| A3 | The comment above `SOFT_FRAG` read as if the set held every character a shell allows | Documentation | Mostly Accurate | Fact-check 23; security-reviewer 2 | for-author | — | ✅ Fixed | — |
| A4 | The research doc said candidate 4 would close the backtick form; its definition leaves the backtick out | Documentation | Incorrect (doc only) | Fact-check 12b | for-author | — | ✅ Fixed | — |
| A5 | The research doc quoted one phrase as the wording of three guides and the README; only one uses it | Documentation | Incorrect (doc only) | Fact-check 19a | for-author | — | ✅ Fixed | The conclusion (no guide needs an edit) was verified. |
| A6 | Three loose statements in the research doc: `$!` without "bash only", and two success tests that did not match the marks in the candidate table | Documentation | Mostly Accurate | Fact-check 7, 11 | for-author | — | ✅ Fixed | — |
| A7 | A test's title said "reads or mentions" for two commands that write another file | Documentation | Mostly Accurate | Fact-check 27 | for-author | — | ✅ Fixed | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The recorded timing of the wider pattern was wrong for `&` and `\|` | performance-reviewer 1; Fact-check 15 (Unverifiable) | Informational | for-author | — | ✅ Fixed (the review's own figures) |
| C2 | `WRITE_PRIMITIVE` takes quadratic time on repeated `sed` on one line | performance-reviewer 2 | Informational | for-orchestrator-synthesis | `fix/loops-stuck-on-approval` C20, Defer | Deferred (inherited; named in the research doc's item 2) |
| C3 | The newly stopped reads are proportionate | security-reviewer 3 | Informational | for-orchestrator-synthesis | — | Acknowledged (no action asked) |
| C4 | `rsync host:CLAUDE.md .` would write the file and gets no opinion; the write itself was not run | security-reviewer, untested candidates | Informational | for-orchestrator-synthesis | — | Deferred (goes with A1's unit, which would look at write forms) |
| C5 | The refusal did not warn about a scratch file that is itself named like an instruction file | an earlier loop's row, due at the hook's next edit | Informational | for-author | `fix/loops-stuck-on-approval` C18, Defer | ✅ Fixed |
| C6 | Commit 7145e206 says the header names the spellings still open; the list was incomplete then | Fact-check 25 (the loop's own records) | Mostly Accurate | for-author | — | Won't-Fix (the branch may only add commits; the header is right now) |

---

## ↩️ Considered Overrides

Scan: pre-filter, 134 of 1150 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/loops-stuck-on-approval` / 2026-12-23 | An unspaced redirect before a bare name gets no opinion | 🟡 → Defer | Its own unit | Closed by this branch. |
| `fix/loops-stuck-on-approval` / 2026-12-23 | The refusal and a scratch file named like an instruction file | 🟢 → Defer | Waits for the hook's next edit | Closed here (C5). |
| `answers-2026-09-20` / 2026-09-21 | A8: writes the guard does not know | 🟡 → Defer | `TODO(A8)`; reopen at the next change to `WRITE_PRIMITIVE` or a live bypass | Inherited, with new forms added (A1). The review's one recorded edit is close to the second trigger, so the unit is asked for. |
| `answers-2026-09-20` / 2026-09-21 | N2: names the text does not hold whole | 🟡 → Defer | `TODO(N2)` | Inherited. |
| `fix/questions-feedback-guard-review-fix-loop` / 2026-11-26 | The hook file is long and grows | 🟢 → Defer | The owner's call under S8 | Inherited; about 20 lines of comments here. |

---

## ✅ Confirmed Good

Left to the confirming pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched, on a loop pass; the confirming pass runs it | The diff adds no exported symbol, flag, key or schema: one regex, comments, tests, records |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `hooks/guard-trusted-writes.py`, the header's Bash SOFT paragraph | A2, security 2 | distinct defects: each names its own missing form |
| 2 | `hooks/guard-trusted-writes.py`, `WRITE_PRIMITIVE` | A1, C2 | distinct defects: one misses writes, one is slow |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
