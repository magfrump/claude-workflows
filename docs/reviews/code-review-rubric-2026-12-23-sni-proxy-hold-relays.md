Commit: 899c1ebc
Fact-check runs: 1

# Code Review Rubric

**Scope:** fix/sni-proxy-hold-relays, `main...HEAD` | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) open; the confirming pass is still to run

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red items. The fact-check's two high-confidence Incorrect verdicts on the upload claim (A1) are about documents: the code does what a full close does with no proxy (127,973 of 2,000,000 bytes arrive, measured by the author and by the security review).

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Research doc and pre-mortem said the check never cuts an upload short; if the server has not read everything when the check fires and then sends, the unread part is lost (128,000 of 2,000,000 bytes arrived) | Fact-check | Incorrect | Fact-check claims 7 and 9; security finding 2 (Low) | for-author | — | ✅ Fixed | 6adfd0d1 states the case and the no-proxy comparison. No code: a server that speaks after a full close loses the same bytes without a proxy, sooner |
| A2 | The root host step ran `python3 -`, which imports from the agent-writable `/workspace` | Security | Medium | security-reviewer finding 1 | for-author | — | ✅ Fixed | 6adfd0d1, `python3 -I -` |
| A3 | A full proxy uses a whole core and logs up to 6.7 MB/s, and a burst of about 500 gone clients filled it where main's does not | Performance | Medium | performance-reviewer finding 1 | for-author | — | ✅ Fixed | 261fe453 raises the soft limit to 8,192; the docs give the log growth |
| A4 | Test docstring gave a wrong reason (a stream peer keeps the relay alive) | Fact-check | Incorrect | Fact-check claim 22 | for-author | — | ✅ Fixed | 261fe453 |
| A5 | Wording narrower or wider than the behaviour: module docstring step 3, "never ended by a time limit", 3.5 KB/s, the no-keepalive row, `/etc/hosts` after a kill, FAIL line count and duration, two guide sentences | Fact-check | Mostly accurate | Fact-check claims 3, 8, 10b, 13b, 15, 16, 19, 20 | for-author | — | ✅ Fixed | 261fe453, 6adfd0d1 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A relay whose server stopped reading mid-upload is held after its client leaves; the guide and research did not say so; same on main | security 3, performance 2 | Low | for-author | — | Fixed: 6adfd0d1 (wording; no code, since an earlier check would cut uploads) |
| C2 | A server that has gone while an idle client stays open holds two descriptors; same on main | performance 3 | Informational | for-author | — | Fixed: 6adfd0d1 lists it |
| C3 | The `/etc/hosts` edit can outlive a killed host step, and another login can take its one connection | security 4 | Low | for-author | — | Fixed: 6adfd0d1 says what to do |
| C4 | Pre-mortem's "cut off" list missed two cases | security 5 | Informational | for-author | — | Fixed: 6adfd0d1 |
| C5 | An older guide row matches the full-proxy `FAIL` line and sends the reader to the restart that empties the log | api-consistency 1 | Minor | for-author | — | Fixed: 6adfd0d1 |
| C6 | Restart advice did not say "inside the container" | api-consistency 2 | Minor | for-author | — | Fixed: 6adfd0d1 |
| C7 | FP-214 joined two root causes | api-consistency 3 | Minor | for-author | — | Fixed: 6adfd0d1 adds FP-215 |
| C8 | Test file header out of date | api-consistency 4 | Minor | for-author | — | Fixed: 261fe453 |
| C9 | `scripts/lib/runtime-log.sh` counts a full proxy's `FAIL` lines as a dead pin | api-consistency 5 | Informational | for-orchestrator-synthesis | — | Acknowledged: unchanged file, and the raised limit makes it rarer; the research doc's "For the dev cycle" item 3 names the follow-up. Revisit trigger: the first `Too many open files` in a runtime log |
| C10 | `RELAYS` is the module's first mutable global | api-consistency 6 | Informational | for-author | — | Acknowledged: the critic asks for nothing. Revisit trigger: a second one is added |
| C11 | One of the six relay tests fails on main's proxy only for a missing name, which commit 881d6dd2's subject does not say | Fact-check claim 25 | Mostly accurate | for-author | — | Acknowledged: the loop's own record, and the research doc's table says it. Revisit trigger: none needed unless the message is quoted as evidence |

---

## ↩️ Considered Overrides

Scan: pre-filter, 95 of 1099 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Gone clients are freed at the shipped timings with the old limit | ✅ Confirmed | `devcontainer-config/cc-sni-proxy.py` `upload()` — "if client_sock.getsockopt(socket.IPPROTO_TCP, socket.TCP_INFO, 1)[0] == TCP_CLOSE:"; FC claim 4 (executed) | code-fact-check | for-orchestrator-synthesis |
| No line between reading the hello and the ALLOW log line changed | ✅ Confirmed | `devcontainer-config/cc-sni-proxy.py` `handle()` — "if not allow.allows(sni):"; FC claim 11 (static; scope covers row) | code-fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `devcontainer-config/cc-sni-proxy.py` `upload()` | FC-7, security 2, security 3, performance 2 | not composed: an earlier check would fix C1 and worsen A1, so neither gets code |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
