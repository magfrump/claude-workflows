Commit: 0fc972f7
Loop closed at 0fc972f7
Fact-check runs: 1, 3, 3
# Code Review Rubric

**Scope:** docs/firewall-residual-gradle-front-end, full branch f2e7a622...0fc972f7 (pass 3, confirming, the loop's cap) | **Reviewed:** 2026-12-15 | **Status: 🟢 PASSES** — 0 red; every amber row fixed (A9, A10 in docs after pass 3); single-sample review; absence of findings is not an attestation

Pass 1 panel (fca40d32): code-fact-check k=1 (opus), security-reviewer (opus, forced: enforcement file). Pass 2 panel (1c21e14c): code-fact-check k=3 (opus), security-reviewer (opus). Delivery mode: self-read (small diff; agents ran `git diff` themselves). Pass 3 panel (0fc972f7): code-fact-check k=3 (opus), security-reviewer (opus). Tokens: pass 1 fc 111k, security 83k; pass 2 fc 128k+129k+133k, security 89k; pass 3 fc 134k+134k+142k, security 86k.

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
| A4 | Pre-mortem item 2 quoted the replaced limit clause | Docs | Stale | Fact-check pass 2 claim 10 (r1, r2, r3) | for-author | — | Fixed | — |
| A5 | Comment cited "questions-archive Q-255", an entry that only summarizes and over-claims; raw output is `answers-11-7-26.txt:11-14` | Docs | Mostly accurate | Fact-check pass 2 claim 5 (r1, r2); security final F4 | for-author | — | Fixed: cites "Q-255; output in docs/human-author/answers-11-7-26.txt" | — |
| A6 | Limit clause named only Gradle names as the open set, narrower than the records; and "refused for the Hosts tried" read as covering plugins.gradle.org, which was served | Docs | Mostly accurate | Fact-check pass 2 claim 7 (r3); security final F2, F3 | for-author | — | Fixed: "refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out" | — |
| A7 | "probed twice" counts only runs with output on record (the Q-214 release block also carried the probe) | Docs | Mostly accurate | Fact-check pass 2 claim 3 (r3) | for-author | — | Fixed: "twice on the host with output on record" | — |
| A8 | Research doc stated the outside Hosts "share a provider's edge" as fact | Docs | Mostly accurate | Fact-check pass 2 claim 9 (r2, r3) | for-author | — | Fixed: recorded as Q-393's unverified belief | — |
| A9 | Research doc cited history-terminal-entries "lines 7 and 15"; the command spans lines 14-15 | Docs | Mostly accurate | Fact-check pass 3 claim 8 (r3) | for-author | — | Fixed after pass 3 (docs only) | — |
| A10 | Research doc's Plan promised a `Live-verified: no` trailer; it sits in the message body, outside git's trailer block (found by `git log --grep`, not by `%(trailers)`) | Docs | Informational | security-reviewer pass 3 F1 | for-author | — | Fixed after pass 3: the Plan line says where it sits (docs only) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "routing among the front end's own tenants is not ruled out" can be read to include the refused outside Hosts on the same provider edge; the evidence supports other Gradle names | security-reviewer F1 | Informational | for-author | — | Fixed (reworded: "routing to other names that front end serves for Gradle, as it did for plugins.gradle.org, is not ruled out") |
| C2 | `docs/working/watching.md:303`, Q-393's closure line, says "The name does not front", broader than its own recorded `plugins.gradle.org fronted=[200 ...]` line, and the new comment cites Q-393 | security-reviewer F2 | Informational | for-author | — | Deferred: watching.md is the dev cycle's to edit; routed in the research doc's "For the dev cycle", item 1, and the marker |
| C3 | Q-393's reading rule ("fronted= matching direct= means the name fronts ... the profile and guide must say so") is met by its plugins.gradle.org line; `guides/cc-isolated-usage.md:1128-1135` still lists the name under "Refuses (403) or ignores Host" and android.txt does not cite 2026-12-15 | security-reviewer final F1 | Low | for-author | — | Deferred: the guide is out of the brief's scope and android.txt states no contrary claim (brief AC3); routed in the research doc's "For the dev cycle", item 2, and the marker |
| C4 | The archive's Q-255 entry over-claims ("can't be used to reach other sites") like Q-393's closure line | Fact-check pass 2 escalation (r1) | Informational | for-author | — | Deferred: folded into "For the dev cycle", item 1 |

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
