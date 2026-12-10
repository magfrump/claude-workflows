Commit: 16b9326b
Fact-check runs: 1
# Code Review Rubric

**Scope:** feat/answers-file-close-line, full branch 08a8cd08..16b9326b (pass 1, `--loop-pass`) | **Reviewed:** 2026-12-09 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 ran a k=1 fact-check, then the security, performance and API-consistency critics in parallel (delivery mode: self-read, the diff saved to the scratch directory). The fixes below land in the commit after 16b9326b and are reviewed by the next pass.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc glosses FP-197 as "owner's answers file dropped"; FP-197 is the board's parser dropping a typed answer line (`docs/working/research-2026-12-09-answers-file-close-line.md:21`) | Docs | Incorrect (doc) | Fact-check claim 6 | for-author | — | Fixed | Re-glossed; notes row 20 adds no parser. |
| A2 | The refusal of a close made without `--file-answered` named only `--answered`, which lands the same close unchecked (`scripts/build-loop.sh:3099`, `:2724`) | API / Security | Inconsistent | api-consistency 1 | for-author | — | Fixed | QDIFF_AWK prints `unflagged` for the file-close shape with no flag, and for one under `--answered` alone whose line cites `docs/human-author/answers-`; the refusal names `--file-answered $i, never --answered`. Tests: `cd_is "$(UF Q-001)" --answered Q-001`, and a session line `(from the chat)` under `--answered` still lands. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The both-flags refusal began `refuse HEAD: Q-NNN`, which SKILL step 3 routes to "merge main in" | api-consistency 2 | Minor | for-author | — | Fixed: now `refuse HEAD: --file-answered Q-NNN is also in --answered ...`; step 3 says it is fixed in the call, like `--migrated` |
| C2 | Row 20's skip missing from SKILL step 7's skip list; header lacked the repeat/unused rule | api-consistency 3 | Minor | for-author | — | Fixed in SKILL and the header; `scripts/dev-cycle.sh:61-89`'s usage summary (outside this brief's files) Deferred: it defers to the lib's table, which lists row 20 |
| C3 | Closed entries make their cited answers files load-bearing; `approval()`'s comment promised the from-suffix for closed entries | api-consistency 4 | Informational | for-author | — | Fixed: retention stated in the lib's row-20 note and SKILL step 7; `approval()` comment narrowed |
| C4 | `--file-answered` reads close to "filed answered" | api-consistency 5 | Informational | for-author | — | Won't-Fix: the brief names the flag |
| C5 | `fileclosed`/`file` vs `cleared`/`clear` naming | api-consistency 6 | Informational | for-author | — | Won't-Fix: private names |
| C6 | Header said "nothing else", but body lines are free (key lines only are compared) | security 1; fact-check 16b | Informational | for-author | — | Fixed: header and QDIFF comment say key lines; a shape failure names the shape required |
| C7 | Row 20 reads REC only when the entry's first answer line is an `ID:` line; an `**Answer:**` line added above hides it | security 2; fact-check 22b | Informational | for-author | — | Fixed (wording): row 20 states the condition. Reaching it needs `--answered` or a hand edit on main, both of which can rewrite the entry anyway |
| C8 | Both-flags refusal "before any entry is judged" is imprecise (runs after `mig_rules`; later rules still run) | fact-check 10 | Mostly accurate | for-author | — | Fixed in the research doc |
| C9 | SKILL step 7 used `--file-answered` through d6 (the image copy), which rejects the flag until a release | fact-check 27 scope | Informational | for-author | — | Fixed (16b9326b): step 7 closes nothing while the image's `build-loop.sh` lacks the flag |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| `check_answer`'s new cost is within noise | ✅ Confirmed (measured, two runs) | 6 cold `--check-answer` calls: 1578/1707 ms at 08a8cd08, 1609/1646 ms at 16b9326b | performance-reviewer (submitted claim; pending execution verification on the terminal pass) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | Span | Fragments | Disposition |
|---|---|---|---|
| `scripts/lib/dev-cycle-read.sh` | 1208-1480 | fact-check 22b, security 2 | distinct defects: both state the same mechanism completely (C7) |
| `scripts/build-loop.sh` | 2905-2914 / 3099 | fact-check 10, api 1, api 2 | distinct defects: refusal wording vs routing (A2, C1) |
