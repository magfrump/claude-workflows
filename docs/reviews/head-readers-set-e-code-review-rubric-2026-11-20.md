# Code Review Rubric — `| head` readers under set -e and pipefail (brief 2026-11-20-head-readers-set-e)

**Commit:** 10acfd66 (reviewed) → fixes in eef227d6 and 1099468f
**Scope:** `21990ee9..HEAD`, branch `fix/head-readers-set-e` | **Reviewed:** 2026-11-20 | **Status: ✅ PASSES (all rows resolved)**. Single-sample review: no findings is not proof that none exist.

One fresh read-only reviewer, given the diff and the brief but not the research doc's conclusions. It covered the correctness of the rewrites against the old output, whether the tests fail on the old code, the completeness of the site table, and the claims in comments and in `docs/working/research-2026-11-20-head-readers-set-e.md`.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc's health-check and review lines were still placeholders, so it did not show that criterion 4 ran. `docs/working/research-2026-11-20-head-readers-set-e.md` | Docs | Incomplete | Fact-check | for-author | — | Fixed 1099468f | Health check recorded (exit 0, 2766 ok), and the review is summarised. |
| A2 | The research doc was not committed and the brief still said `Status: open`. | Docs | Incomplete | Fact-check | for-author | — | Fixed 1099468f | Force-added; Status set to done. |
| A3 | The health check's first run failed one case: `test/skills/code-review-factcheck-replication.bats` pins Gate 1h's sed text. | Tests | Regression | Health check | for-author | — | Fixed eef227d6 | It now pins the new `/re/{s///p;q;}` expressions. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The site table's line numbers are base-commit positions. | Fact-check | Informational | for-author | — | Fixed: marked as at 21990ee9, with the branch-tip numbers of the fixed sites. |
| C2 | The test comment and names said "about 200 KB"; the fixtures are over 250 KB. `test/code-review-gate.bats` | Fact-check | Low | for-author | — | Fixed 1099468f |
| C3 | "An unreadable report still fails" implied the site is reached when it is not: `[ -r ]` comes first. `scripts/self-improvement.sh:1699` | Fact-check | Low | for-author | — | Fixed: now says a sed read error still fails the run. |
| C4 | The table rows for `si-morning-summary.sh:281` and `:761` understated the size, and the fallback overwrite. | Fact-check | Informational | for-author | — | Fixed in the research doc. |
| C5 | `health-check.sh:555`, the twin of `self-improvement.sh:824`, was missing from the table. | Fact-check | Informational | for-author | — | Fixed: row added (safe). |
| C6 | In bash 5.1+, a here-string over the pipe capacity goes through a temp file, so the >64 KiB case needs a writable TMPDIR. | Security | Informational | for-author | — | Won't-Fix: the pipefail loop accepted the same trade under S3 (reuse the existing fix shape). |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| sed first-match rewrites | Good | Identical to the old `sed \| head -1` output on mixed, reordered and `**Commit:**Commit:` fixtures; an empty regex reuses each block's own address | Fact-check (run) | for-author |
| here-string awk | Good | `<<<` adds one newline, as `printf '%s\n'` did, including for an empty list | Fact-check | for-author |
| Tests fail on old code | Good | All three new cases exit 141 against the old scripts and pass at HEAD; each fails only at its own site | Test review (run) | for-author |
| Site coverage | Good | A re-scan of `scripts/` that follows `\` continuation lines found no missing site that can abort a script | Test review | for-author |
