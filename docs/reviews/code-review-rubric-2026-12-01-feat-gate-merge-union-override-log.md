Commit: d4d938ad
Fact-check runs: 1, 1, 3, 1

# Code Review Rubric

**Scope:** feat/gate-merge-union-override-log; pass 3 (final confirming): full branch 11057df9..d4d938ad | **Reviewed:** 2026-12-02 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) open after the pass-3 fix commit; its text delta re-checked by a one-replicate fact-check (see the research doc's review section)

Pass 1 (`--loop-pass`, fact-check k=1, security, performance, api-consistency). Pass 2 (`--loop-pass`, delta, fact-check k=1; critics gated off: the delta is comments, header text, research prose and one refusal-reason string, whose consumer contract (the "conflicts with the default branch" prefix) the pass-1 api-consistency critic already cleared). Agent reports were kept out of the repo (in the build loop's scratch dir): the shared `docs/reviews/code-fact-check-report.md` and dated critic files would themselves conflict across parallel branches. Delivery mode: inline-diff-only (agents read one saved diff file and the enclosing code themselves).

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand. Each must carry a resolution or author note.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Research doc says nine bats tests; the branch adds eight. | Docs | Incorrect (high), doc only | Fact-check (claim 14) | for-author | — | ✅ Fixed | Research doc "Tests" corrected. |
| A2 | `--main-log` header: "an amended or hand-resolved merge is other" is stale for a hand-resolved merge whose tree equals the union result (`scripts/build-loop.sh:175-176`). | Docs | Stale | Fact-check (16b); security-reviewer finding 2; api-consistency 3 | for-author | 2026-10-12 `feat/build-loop-u3b2` (twin derivations) | ✅ Fixed | Header adds "unless its tree equals that union merge's". |
| A3 | `log_class` comment: "as land and a default git merge write it" is stale (`scripts/build-loop.sh:2386-2388`). | Docs | Stale | Fact-check (25) | for-author | — | ✅ Fixed | Reworded to the gate's merge (default merge or the override log's union). |
| A4 | Research doc: numstat "REMOVED is 0 exactly when" fails for binary-detected blobs (`-` printed even with `--text`). | Docs | Mostly accurate | Fact-check (5a) | for-author | — | ✅ Fixed | Stated, with the fail-closed consequence. |
| A5 | Research doc and `gate_merge` comment: reasons print whenever the conflict is only in UNION_LOGS, not only "when the union was tried"; the multi-base reason was not in `PATH: why` form. | Docs / API | Mostly accurate | Fact-check (7b, 22b); api-consistency 1 | for-author | — | ✅ Fixed | Comments reworded; multi-base reason now "PATH: the merge has more than one merge base; only a single-base merge union-merges" (test updated). |
| A6 | Research doc: union 5 never makes the log conflict, so it tests only the other-file half of the committed `.gitattributes`. | Docs | Mostly accurate | Fact-check (9) | for-author | — | ✅ Fixed | Reworded; cites the security critic's probe 2 for the log half. |
| A7 | `--check` header: "a regular file" is mode 100644 only. | Docs | Mostly accurate | Fact-check (17) | for-author | — | ✅ Fixed | Header says mode 100644 and text (not binary). |
| A8 | `inserts_only` comment omits that a binary-detected blob returns 1, and that "git failed" includes stderr. | Docs | Mostly accurate | Fact-check (21) | for-author | — | ✅ Fixed | Comment updated. |
| A9 | Header `refuse BRIEF` and `--land-cycle` entries did not state the ` (PATH: REASON)` suffix or that --land-cycle shares the union. | API | Minor (lifted by fact-check 17/22b overlap) | api-consistency 2, 4 | for-author | — | ✅ Fixed | Both entries now state it; the "anything else there refuses ... naming the file" overclaim removed. |
| A10 | Pass 2: a conflict merge-tree lists no path for (a split directory rename) beside the log made the union re-run conflict and print "(override-log: its union merge still conflicts)", naming the wrong file; four texts said reasons appear only when the conflict is only in the log. | Docs / API | Mostly accurate (executed) | Fact-check pass 2 (claims 2, 7, 8, 11) | for-author | — | ✅ Fixed (confirmed by pass 3) | The re-run's conflict now returns today's line with no reason; texts say "every conflicted path merge-tree lists"; new test union 6 (split rename). |
| A11 | Research doc said suite results are "recorded in the review section below", but that section was a placeholder. | Docs | Incorrect (high), doc only | Fact-check pass 3 (r1, r3) | for-author | — | ✅ Fixed | Review section filled; results at d4d938ad recorded. |
| A12 | --land-cycle and --check headers: a log-only conflict "carries (REASON)" / "the union refuses it" also read as covering a union re-run that still conflicts, which prints the plain line; the two headers named the suffix differently. | Docs / API | Mostly accurate; Minor | Fact-check pass 3 (r1, r2, r3); api-consistency 1, 2 | for-author | — | ✅ Fixed | Both say "one of the union's checks refuses it" and "(PATH: REASON)", and that a re-run that still conflicts prints none. |
| A13 | Research doc details: git_harden exports three variables (only core.attributesFile goes through GIT_CONFIG_COUNT); the split-rename test is second in file order and came with its fix; "For the dev cycle" said "when the union was tried". gate_merge comment: "regular file" is mode 100644. | Docs | Mostly accurate | Fact-check pass 3 (r1, r2, r3) | for-author | — | ✅ Fixed | All four reworded. |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Research doc's default-Myers cut-off rationale is unverifiable here. | Fact-check (5b) | Unverifiable | for-author | — | ✅ Fixed (claim removed) |
| C2 | A caller `merge.union.driver` that writes a supersequence of both sides passes the result check. | security-reviewer 1 | Informational (out of scope, S1) | for-author | — | 🟢 Accepted (pre-mortem family 9 residual) |
| C3 | `--main-log` re-derives the union per union-landed merge (~51 ms vs ~9 ms each). | performance-reviewer 1 | Low | for-author | — | 🟢 Accepted (linear, rare) |
| C4 | The union merge-tree writes its result blob into the object store even when refused. | performance-reviewer 2 | Informational | for-author | — | 🟢 Accepted (plain merge already writes one) |
| C5 | `merge-base --all` runs twice on the conflict path. | performance-reviewer 3 | Informational | for-author | — | 🟢 Accepted (clean_merge needs it in gate_merge) |
| C7 | A union re-run that still conflicts (or a degraded union) prints the plain line, so an operator cannot see the union was tried. | security-reviewer pass 3, 1 | Informational | for-orchestrator-synthesis | — | 🟢 Accepted (the remedy is the same; union 1 catches a git whose union stops working) |
| C8 | Caller config could steer the driver (merge.renormalize, attr.tree / GIT_ATTR_SOURCE on git 2.40+). | security-reviewer pass 3, 2 | Informational (out of scope, S1) | for-author | — | 🟢 Accepted (needs a crafted caller config; hardening idea for a newer git: unset GIT_ATTR_SOURCE, add attr.tree= to HARDEN) |
| C9 | No test drives --land-cycle into a union refusal; its line then has two "; " separators. | api-consistency pass 3, 3 | Minor | for-orchestrator-synthesis | — | 🟢 Accepted (shares merge_result; the dev cycle routes on "refuse HEAD") |
| C10 | The multi-base reason names only the first listed path. | api-consistency pass 3, 5 | Informational | for-author | — | 🟢 Accepted (exact while UNION_LOGS has one file) |
| C11 | Duplicate `union_refused ""` in union 6. | Fact-check pass 3 (r1, r3) | Informational | for-author | — | ✅ Fixed |
| C6 | Reasons say "a side" without naming which. | api-consistency 5 | Informational | for-author | — | 🟢 Accepted (script does both elsewhere) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/build-loop-u3b2` / 2026-10-12 | Two merge-tree derivations (merge_result, clean_merge) can drift | 🟢 Consider → Defer | "Revisit trigger: the next change to merge_result (make it take both sides and let clean_merge call it)" | Trigger fired; this branch does exactly that (`gate_merge`), test union 7. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A conflict on an unlisted path prints exactly today's refusal line. | ✅ Confirmed (executed) | `scripts/build-loop.sh:1753` `${tree:+ ($tree)}`; union 6 asserts `union_refused ""` | code-fact-check, api-consistency | for-orchestrator-synthesis |
| A caller-config union driver that drops a line is refused, naming the file. | ✅ Confirmed (executed) | union 4, `GIT_CONFIG_VALUE_0='printf X > %A'` | code-fact-check | for-orchestrator-synthesis |

---

## ⏭️ Skipped Core Critics

None (security, performance and api-consistency ran; architecture and test-strategy not triggered: no module-structure change, and tests accompany the source change).

---

## 🧩 Composition check

No multi-source co-located clusters qualified (every 🟡 row is a doc/comment row with its own complete fix).
