Commit: f08ccf43
Fact-check runs: 1

# Code Review Rubric

**Scope:** test/three-test-gaps, main...HEAD | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS** — loop pass 1 of a review-fix loop; every finding below is fixed or closed

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

All in `docs/working/research-2026-12-23-three-test-gaps.md`.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The wider failure-pattern grep is said to find "no entry for these files", but it returns FP-139, FP-140 and FP-142, which concern the egress lists | Docs | Incorrect | Fact-check claim 8b | for-author | — | ✅ Fixed in the commit that adds this rubric | — |
| A2 | `fo_due` is described as true only past the deadline; it is also true after any failed check | Docs | Mostly accurate | Fact-check claim 2 | for-author | — | ✅ Fixed in the commit that adds this rubric | — |
| A3 | The old deadline tests are said to read only the message; they also asserted that settings stay off | Docs | Mostly accurate | Fact-check claim 4 | for-author | — | ✅ Fixed in the commit that adds this rubric | — |
| A4 | Pinning names is called the only option that catches every widening edit; the pruned hash option does too | Docs | Mostly accurate | Fact-check claim 12 | for-author | — | ✅ Fixed in the commit that adds this rubric | — |
| A5 | Option 3 catches `#scholar.google.com` only if its exception requires that comment to be there | Docs | Mostly accurate | Fact-check claim 14b | for-author | — | ✅ Fixed in the commit that adds this rubric | — |
| A6 | Options 4 and 5 are said to need the same edits; a replaced name or port needs one only under 5 | Docs | Mostly accurate | Fact-check claim 15 | for-author | — | ✅ Fixed in the commit that adds this rubric | — |
| A7 | The spread of the whole-file times is given as 2.3; two runs of one file differ by 2.7 | Docs | Mostly accurate | Fact-check claim 19b | for-author | — | ✅ Fixed in the commit that adds this rubric | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The new egress case no longer pinned the result of `base` plus a granted profile, as the android case had (`test/cc-isolated-functions.bats`) | security-reviewer 1, fact-check claim 27 | Informational | for-author | — | ✅ Fixed in the commit that adds this rubric: a last check grants `android` for real |
| C2 | A scrub that stops between 1300 and about 2046 deletions still passed (`test/scripts/dev-cycle.bats`) | security-reviewer 2 | Informational | for-author | — | ✅ Fixed in the commit that adds this rubric: the single line now nests 2040 deep |
| C3 | A hidden file such as `egress/.x.txt` is seen by neither the new case nor the launcher's manifest | security-reviewer 3, fact-check claim 27 | Informational | for-author | — | Won't-Fix: `--register` refuses such a name, so only a hand-written grant could use it (constraint S1, honest slips only), and the manifest is in a script this brief may not change. The override log cannot be edited on a self-merge branch, so this row is the record |
| C4 | The research doc missed that `test/init-firewall-rules.bats` already pins `claude-config.txt` and checks part of `scholar.txt` | orchestrator, security-reviewer 1 | Low | for-author | — | ✅ Fixed in the commit that adds this rubric |

---

## ↩️ Considered Overrides

Scan: pre-filter, 186 of 1114 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/egress-android-review-fix-loop` / 2026-11-26 | The composition case guards `android.txt` only, and a lost `#` in `base.txt` is hidden | 🟢 Consider → Defer | "A case per profile is a unit of its own" | This branch is that unit: every profile is now covered. |

---

## ✅ Confirmed Good

Left to the final pass.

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
