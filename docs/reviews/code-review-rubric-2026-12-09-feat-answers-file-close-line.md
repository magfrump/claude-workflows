Commit: fc38bad5
Fact-check runs: 1, 3, 3
# Code Review Rubric

**Scope:** feat/answers-file-close-line, full branch 08a8cd08..fc38bad5 (passes 1-3) | **Reviewed:** 2026-12-09 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 3 (confirming, k=3, merged report `code-fact-check-report-2026-12-09-answers-file-close-line-confirm.md`) found one doc Incorrect and five Mostly accurate rows (A5, C14-C17), all fixed in the commit after fc38bad5. That ends iteration 3 of the hard cap (`workflows/review-fix-loop.md`): no red remains and every amber row is resolved, so the loop exits on clean convergence; the post-pass-3 fixes (including the `held` narrowing, a code change with a new test) are not re-reviewed by a fourth pass, and passes 2 and 3 ran no critic panel (pass 1's covered the code before those fixes). Pass 2 (meant as the confirming pass, k=3, merged report `code-fact-check-report-2026-12-09-answers-file-close-line-final.md`) found an Incorrect and a misdirecting refusal, so it ended at the fact-check and its fixes go to a further confirming pass with the full panel (rows A3-A4, C10-C13). Pass 1 ran a k=1 fact-check, then the security, performance and API-consistency critics in parallel (delivery mode: self-read, the diff saved to the scratch directory). The fixes below land in the commit after 16b9326b and are reviewed by the next pass.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc glosses FP-197 as "owner's answers file dropped"; FP-197 is the board's parser dropping a typed answer line (`docs/working/research-2026-12-09-answers-file-close-line.md:21`) | Docs | Incorrect (doc) | Fact-check claim 6 | for-author | — | Fixed | Re-glossed; notes row 20 adds no parser. |
| A2 | The refusal of a close made without `--file-answered` named only `--answered`, which lands the same close unchecked (`scripts/build-loop.sh:3099`, `:2724`) | API / Security | Inconsistent | api-consistency 1 | for-author | — | Fixed | QDIFF_AWK prints `unflagged` for the file-close shape with no flag, and for one under `--answered` alone whose line cites `docs/human-author/answers-`; the refusal names `--file-answered $i, never --answered`. Tests: `cd_is "$(UF Q-001)" --answered Q-001`, and a session line `(from the chat)` under `--answered` still lands. |
| A3 | SKILL step 7's new skip clause pointed "(below)" to a close described above (`skills/dev-cycle/SKILL.md:1014`) | Docs | Incorrect (doc) | Fact-check pass 2 claim 1 | for-author | — | Fixed | "(above)". |
| A4 | With no flag, a session-shaped close `(from the chat)` was refused as "closed as from an answers file ... never --answered" (`scripts/build-loop.sh:2747`, `:3115`) | API | Mostly accurate (behavioural message) | Fact-check pass 2 claim 4 | for-author | — | Fixed | The no-flag branch also requires the line to cite `docs/human-author/answers-`; the session-shaped line refuses as `gone` naming `--answered`. Test added. |
| A5 | The research doc's Tests section pointed to gate output "in the commit log", which no commit holds | Docs | Incorrect (doc) | Fact-check pass 3 claim 1 | for-author | — | Fixed | The section names the rubric and quotes the runs. |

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
| C10 | Plan D8's note still said every other answer line needs `--answered` | Fact-check pass 2 claim 2 (Stale) | Stale | for-author | — | Fixed: an "Amended 2026-12-09" note under D8 |
| C11 | Row 94's "writes no answer line but the two" omitted in-session answers | Fact-check pass 2 claim 3 | Mostly accurate | for-author | — | Fixed |
| C12 | Header said the no-flag close names `--file-answered`; a `--migrated`-marked entry refuses as `gone` | Fact-check pass 2 claim 5 | Mostly accurate | for-author | — | Fixed in header and awk comment; commit fbc0b3a1's body is history: Won't-Fix (no new commit can edit it) |
| C13 | Family 7: only the exact step-7 shape is refused under `--answered` alone | Fact-check pass 2 claim 6 | Mostly accurate | for-author | — | Fixed: residual stated (research doc, QDIFF comment) |
| C14 | `held` fired on another ID's `Q-NNN:` line, which `check_answer` ignores, with a false reason | Fact-check pass 3 claim 2 | Mostly accurate (behavioural, fails closed) | for-author | — | Fixed: `fa` counts only the ID's own line or an answer label; message and test updated |
| C15 | Family 8 wording, same cause | Fact-check pass 3 claim 3 | Mostly accurate | for-author | — | Fixed |
| C16 | Step 9 routed `refuse HEAD: --file-answered` "like --migrated", which the remedy sentence makes a stop | Fact-check pass 3 claim 4 | Mostly accurate | for-author | — | Fixed in SKILL; commit fbc0b3a1's body is history: Won't-Fix |
| C17 | Step 7 did not say an entry already holding its own answer line stays open | Fact-check pass 3 claim 5 | Mostly accurate | for-author | — | Fixed |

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
