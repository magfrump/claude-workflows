Commit: 90b2e60d
Fact-check runs: 1
# Code Review Rubric

**Scope:** feat/first-open-host-tool, full branch `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (pass 1, `--loop-pass`, at 90b2e60d; the docs/reviews files the branch copies from feat/first-open-check were context only). Pass 1 covers the earlier branch's never-re-read A12-A19 fixes. | **Reviewed:** 2026-12-09 | **Status: 🔴 DOES NOT PASS as reviewed** — 1 red (R1), fixed in the pass-1 fix commit; pass 2 re-reviews the fixes.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The walk matched configuration names case-sensitively: a checkout holding only `.MCP.json` (or `.claude/Settings.json`, `.Claude/skills/...`) read as "no configuration" and settings went on, while a case-insensitive filesystem (macOS, a Windows directory under WSL) would load it unread | Security | High (Medium confidence) | security-reviewer #1 | `devcontainer-config/cc-first-open.sh:233-239`, `:316` | for-author | — | Fixed (pass-1 fix): the walk matches those names in any case; a variant is unacknowledgeable and counts as configuration, and the fall-through arm now counts too |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A reviewed interpreter's first argument needed no slash: `.mcp.json` `node inspect tools/x.js` digested a root file `inspect` while node's debugger loaded the undigested `tools/x.js` (`cc-first-open.sh:83`) | Security | Medium (Low confidence) | security-reviewer #2 | for-author | — | Fixed (pass-1 fix): the interpreter's argument must be a path with a slash | — |
| A2 | Per-match loops over an instruction file's `@` imports, `.gitattributes` and `.gitmodules` had no deadline and no cap: one 16 MiB AGENTS.md took 106 s and 425 MB with FO_TIMEOUT=2, silently (`cc-first-open.sh:275-282`) | Performance | High | performance-reviewer #1 | for-author | — | Fixed (pass-1 fix): at most FO_SHOW matches per file, each cut to 500 bytes | — |
| A3 | Research doc says `cc-isolated.sh` is +16 / -5 at facc8648; it is +19 / -8 (`research-2026-12-04-first-open-check-build.md:65`, `:167`) | Documentation | Stale | fact-check claim 15 | for-author | — | Fixed (pass-1 fix) | — |
| A4 | Tool comments overstate or understate: what turns settings off (links, non-regular files), FO_MAX_READ "any other file", FO_TIMEOUT covering the screen, which `$CLAUDE_PROJECT_DIR` spellings are modelled (`cc-first-open.sh:16-18`, `:27-29`, `:93`; research `:133`) | Documentation | Mostly Accurate | fact-check claims 3, 5, 6, 7, 16; api-consistency F1 (comment half); performance #3 | for-author | — | Fixed (pass-1 fix) | — |
| A5 | Present-tense caller comments (`fo_launch` "called by the launch action", `FO_CLAUDE` "read by cc-isolated.sh", `fo_trust` "the launcher calls this") are true only once wired, and §9's list for the second unit never reverted the "NOT YET WIRED" header (`cc-first-open.sh:344`, `:347`, `:392`; research §9) | Documentation / Architecture | Mostly Accurate; Minor | fact-check claim 13; architecture #1 | for-author | — | 🟡 Acknowledged; §9 bullet added (pass-1 fix) | Revisit trigger: the second unit's wiring; §9 now lists replacing the header and re-checking these comments. Override-log row 2026-12-09. |
| A6 | The "anchor it at $CLAUDE_PROJECT_DIR" reason was printed for `npx some-tool`, `uvx tool`, `echo hi`, where anchoring cannot help (`cc-first-open.sh:115-118`) | API / Documentation | Mostly Accurate; Minor | fact-check claim 17; api-consistency F4 | for-author | — | Fixed (pass-1 fix): only a path with a slash, or an interpreter's script, gets it | — |
| A7 | "The 24 cases are otherwise as at facc8648" omits the device-link case's `bash -c`; "all 24 failed with `fo_launch: command not found`" was 23 (research `:161`; 12-09 doc `:13`, `:19`) | Documentation | Mostly Accurate | fact-check claims 19, 23 | for-author | — | Fixed (pass-1 fix) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | An overrun in the last file, record or named script was never reported: the check passed as complete | performance-reviewer #2 | Low | for-author | — | Fixed (pass-1 fix): a final `fo_due` |
| C2 | `fo_screen`'s full print runs after the deadline (about 40% of scan time at 200 settings files) | performance-reviewer #3; fact-check claim 6 | Informational | for-author | — | Fixed (pass-1 fix): the FO_TIMEOUT comment says so; no code change |
| C3 | A settings file is hashed (up to 64 MiB) before the 1 MiB check rejects it | performance-reviewer #4 | Informational | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C4 | `FO_MAX_BYTES` / `FO_MAX_READ` names do not follow `cc-exit-scan.sh`'s `<PREFIX>_MAX_<SCOPE>_BYTES` | api-consistency F1 | Minor | for-author | — | Won't-Fix for the rename (override-log 2026-12-09); comment fixed under A4 |
| C5 | Nothing marks which `fo_*` functions the launcher may call | api-consistency F2 | Minor | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C6 | The check reports through globals and always returns 0, unlike the sibling checks' return codes | api-consistency F3 | Informational | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C7 | Until the second unit lands, the commit gate's patterns do not match the tool | architecture #2 | Informational | for-orchestrator-synthesis | — | Won't-Fix (override-log 2026-12-09) |
| C8 | The screen does not name every digested file (skills without a shell line; entries past FO_SHOW) | security-reviewer #3 | Informational | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C9 | The tool is inert on main until the second unit (D1); `--setting-sources user` appears five times (D4) | tech-debt-triage D1, D4 | Low | for-orchestrator-synthesis | — | Won't-Fix (override-log 2026-12-09) |
| C10 | No line headroom under the ~400-line cap; the unit sits at the ~800-line review limit | tech-debt-triage D2 | Medium (advisory) | for-orchestrator-synthesis | — | Won't-Fix (override-log 2026-12-09): the fixes were fitted (tool 396 lines, unit 800) |
| C11 | Test scaffolding the second unit must remove fails nothing if missed | tech-debt-triage D5 | Low | for-orchestrator-synthesis | — | Deferred: §9's last bullets list it; the handoff marker asks the cycle to copy them into the unit-2 brief (override-log 2026-12-09) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/first-open-check` / 2026-12-07 | A11: four names for one concept | 🟡 → Acknowledged | Renaming touches launcher, record and guide at once | Inherited — not re-flagged. |
| `feat/first-open-check` / 2026-12-07 | A20 / C9: allowlists model Claude Code 2.1.336 | 🟡 → Acknowledged | Version watch is the dev cycle's | Inherited — not re-flagged. |
| `feat/first-open-check` / 2026-12-07 | C1-C8, C10-C12 (FO_ prefix, digest order, records not blessed, jq processes, walk tests, re-walk, permission keys, `${VAR}` in url, front-matter line regex, contract notes, two lists) | 🟢 → Won't-Fix | As recorded | Inherited — not re-flagged; performance #4 and api-consistency F1 cite new evidence (rows C3, C4 here). |

---

## ✅ Confirmed Good

Not collected on a `--loop-pass` (Stage 2.5 skipped; routed endorsement claims stay pending execution verification for the confirming pass).

---

## ⚠️ Unverified Findings

All findings' evidence resolved. R1's last step (that Claude Code opens a case variant on a case-insensitive filesystem) is inferred, not run; the fix fails closed either way.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied. Contextual: architecture-review (new module) and tech-debt-triage (>500 lines) ran; test-strategy, dependency-upgrade and ui-visual-review were not triggered.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `cc-first-open.sh:115-118` | FC-17, api-F4 | distinct defects: both state the same mechanism and fix completely (A6) |
| 2 | `cc-first-open.sh:28-29`, `:339` | FC-6, perf-3 | distinct defects: same mechanism stated by both (A4, C2) |
| 3 | `cc-first-open.sh:252-295` | perf-1, perf-2, FC-5 | distinct defects: unbounded per-match work (A2) and the unreported final overrun (C1) |
| 4 | `cc-first-open.sh:344-392`, research §9 | FC-13, arch-1 | distinct defects: stale tense (A5) and a missing to-do line (A5), one row |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
