Commit: fca40d32
Fact-check runs: 1
# Code Review Rubric

**Scope:** docs/firewall-residual-gradle-front-end, full branch f2e7a622...fca40d32 (pass 1, `--loop-pass`) | **Reviewed:** 2026-12-15 | **Status: 🟡 PASS WITH CONDITIONS** — 3 amber item(s) fixed in 3921af95 and the next commit; re-review pending

Pass 1 panel: code-fact-check k=1 (opus), security-reviewer (opus, forced: enforcement file). Delivery mode: self-read (small diff; agents ran `git diff` themselves).

---

## 🔴 Must Fix

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Research doc attributed the 2026-11-07 command and result quote to the archive's Q-255 entry; they are in `docs/working/history-terminal-entries-2026-11-18.md:7,:15` and `docs/human-author/answers-11-7-26.txt:11-14` | Docs | Mostly accurate | Fact-check claim 13 | for-author | — | Fixed (3921af95) | — |
| A2 | Research doc said the old comment line was 141 characters; it is 139 | Docs | Mostly accurate | Fact-check claim 15 | for-author | — | Fixed (3921af95) | — |
| A3 | Commit fca40d32's body says "the firewall suites pass" while pass 1 had confirmed only `test/init-firewall-rules.bats` | Docs | Mostly accurate | Fact-check claim 18 | for-author | — | Fixed: the full set of suites the brief names is run and recorded before the marker; the immutable commit body is otherwise left as is | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "routing among the front end's own tenants is not ruled out" can be read to include the refused outside Hosts on the same provider edge; the evidence supports other Gradle names | security-reviewer F1 | Informational | for-author | — | Fixed (reworded: "routing to other names that front end serves for Gradle, as it did for plugins.gradle.org, is not ruled out") |
| C2 | `docs/working/watching.md:303`, Q-393's closure line, says "The name does not front", broader than its own recorded `plugins.gradle.org fronted=[200 ...]` line, and the new comment cites Q-393 | security-reviewer F2 | Informational | for-author | — | Deferred: watching.md is the dev cycle's to edit; routed in the research doc's "For the dev cycle", item 1, and the marker |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/egress-android-review-fix-loop` / 2026-11-26 | The RESIDUAL comment at `devcontainer-config/init-firewall.sh:1248` names no 2026-11-07 result for `plugins-artifacts.gradle.org` (rubric C5 of that loop) | 🟢 Consider → Defer | Out of that brief's scope; routed to the cycle | Resolved by this branch: the comment now names the 2026-11-07 and 2026-12-15 results. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Diff to `init-firewall.sh` is comment-only | ✅ Confirmed | executed: every changed line starts with `#`; `bash -n` rc=0; `hooks/live-verify-gate.sh` on the staged diff rc=0 | Fact-check claim 17 (executed), security-reviewer | for-orchestrator-synthesis |
| Each probe clause matches the recorded output | ✅ Confirmed | `343660d0:docs/human-author/answers-12-15-26.txt:23-26`; `answers-11-7-26.txt:11-14`; `answers-9-23-26.txt:223-232` | Fact-check claims 1-6 | for-orchestrator-synthesis |

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | copy-only diff; no fact-check claim in domain | `git diff --stat`: one comment block and one markdown doc |
| api-consistency-reviewer | no public API surface touched | no exported symbol, flag, schema or config key in the diff |

## 🧩 Composition check

No multi-source co-located clusters qualified.
