Commit: 862d8779
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** test/three-test-gaps, main...HEAD | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS** — final confirming pass (iteration 2 of 3, full branch); every amber is fixed. It raised two ambers in the branch's own records, so no closing line is added; their fixes were checked by the fix-drift lite check, not by another full pass

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

A1 to A8 are in `docs/working/research-2026-12-23-three-test-gaps.md`. A1 to A7 are from pass 1; A8 and A9 from the final pass.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The wider failure-pattern grep is said to find "no entry for these files", but it returns FP-139, FP-140 and FP-142, which concern the egress lists | Docs | Incorrect | Fact-check claim 8b | for-author | — | ✅ Fixed in 8c42039d | — |
| A2 | `fo_due` is described as true only past the deadline; it is also true after any failed check | Docs | Mostly accurate | Fact-check claim 2 | for-author | — | ✅ Fixed in 8c42039d | — |
| A3 | The old deadline tests are said to read only the message; they also asserted that settings stay off | Docs | Mostly accurate | Fact-check claim 4 | for-author | — | ✅ Fixed in 8c42039d | — |
| A4 | Pinning names is called the only option that catches every widening edit; the pruned hash option does too | Docs | Mostly accurate | Fact-check claim 12 | for-author | — | ✅ Fixed in 8c42039d | — |
| A5 | Option 3 catches `#scholar.google.com` only if its exception requires that comment to be there | Docs | Mostly accurate | Fact-check claim 14b | for-author | — | ✅ Fixed in 8c42039d | — |
| A6 | Options 4 and 5 are said to need the same edits; a replaced name or port needs one only under 5 | Docs | Mostly accurate | Fact-check claim 15 | for-author | — | ✅ Fixed in 8c42039d | — |
| A7 | The spread of the whole-file times is given as 2.3; two runs of one file differ by 2.7 | Docs | Mostly accurate | Fact-check claim 19b | for-author | — | ✅ Fixed in 8c42039d | — |
| A8 | "Each new assertion ... the test as it was before passes there" is untrue of the last egress check, which restores one the old case had; and the count of 1200 clean lines had no planted fault of its own | Docs | Mostly accurate | Fact-check claim 1 (r1, r2; r3 Verified) | for-author | — | ✅ Fixed in the commit that adds this row: the exception is stated, and a fault for the count was run (the old test passes, the new one fails) | — |
| A9 | Commit 8c42039d says "366 code lines against main"; the branch changes 82. The two-dot count also took in `main`'s later commits | Commit message | Incorrect | Fact-check claim 30 (all three) | for-author | — | ✅ Fixed in the commit that adds this row, whose message gives the right count; the old message itself cannot be edited, since the branch only gains commits | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The new egress case no longer pinned the result of `base` plus a granted profile, as the android case had (`test/cc-isolated-functions.bats`) | security-reviewer 1, fact-check claim 27 | Informational | for-author | — | ✅ Fixed in 8c42039d: a last check grants `android` for real |
| C2 | A scrub that stops between 1300 and about 2046 deletions still passed (`test/scripts/dev-cycle.bats`) | security-reviewer 2 | Informational | for-author | — | ✅ Fixed in 8c42039d: the single line now nests 2040 deep |
| C3 | A hidden file such as `egress/.x.txt` is seen by neither the new case nor the launcher's manifest | security-reviewer 3, fact-check claim 27 | Informational | for-author | — | Won't-Fix: `--register` refuses such a name, so only a hand-written grant could use it (constraint S1, honest slips only), and the manifest is in a script this brief may not change. The override log cannot be edited on a self-merge branch, so this row is the record |
| C4 | The research doc missed that `test/init-firewall-rules.bats` already pins `claude-config.txt` and checks part of `scholar.txt` | orchestrator, security-reviewer 1 | Low | for-author | — | ✅ Fixed in 8c42039d |
| C5 | The research doc says FP-142 is about a list too wide; it is about who can replace a profile | Fact-check claim 7 | Mostly accurate | for-author | — | ✅ Fixed in the commit that adds this row |
| C6 | Option 3 of the design decision needs two exceptions, not one: the `.frame.claudeusercontent.com` comment in `base.txt` also holds only an entry | Fact-check claim 10 | Mostly accurate | for-author | — | ✅ Fixed in the commit that adds this row; the choice stands |

---

## ↩️ Considered Overrides

Scan: pre-filter, 186 of 1114 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/egress-android-review-fix-loop` / 2026-11-26 | The composition case guards `android.txt` only, and a lost `#` in `base.txt` is hidden | 🟢 Consider → Defer | "A case per profile is a unit of its own" | This branch is that unit: every profile is now covered. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Each in-loop deadline check of `cc-first-open.sh`, removed alone, fails one deadline test, and the message names the loop | ✅ Confirmed | executed: three checks, each planted two ways | security-reviewer, submitted claim 37 | for-orchestrator-synthesis |
| A name added to a top-level egress profile, or a listed port changed, fails the egress case. Not covered: an exact second copy of a listed name; a profile and its list edited together; dot-named or subdirectory files | ✅ Confirmed | executed: nine named edits, ten appends, 49 port changes | security-reviewer, submitted claim 36 | for-orchestrator-synthesis |
| A scrub that stops after 2000 deletions in a line, or does not rewind, fails the scrub case. A stop at 2040 or more passes; the missing rewind is caught first by a check already on `main` | ✅ Confirmed | executed: stops at 2000 and 2039 fail, 2040 passes | security-reviewer, submitted claim 38 | for-orchestrator-synthesis |
| Every comment in the three test files matches what the code does | ✅ Confirmed | executed and read, all three runs | fact-check | for-orchestrator-synthesis |
| The changed cases take no measurable extra time | ✅ Confirmed | executed: user CPU ranges overlap `main`'s in 3 to 4 alternating pairs per file | performance-reviewer | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface is touched | the diff is three `.bats` files and one working doc |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
