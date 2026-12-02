Commit: 3a663e0c

# Code Review Rubric: feat/approval-reask-scan

**Scope:** `git diff 4ede9fb3...HEAD` (full branch, pass 1 of the review-fix loop, `--loop-pass`): `scripts/approval-reask-scan.sh`, `test/scripts/approval-reask-scan.bats`, `docs/working/research-2026-12-02-approval-reask-scan.md`.
**Pass 1:** code-fact-check k=1 (24 claims: 16 Verified, 6 Mostly accurate, 2 Incorrect); security, performance and API-consistency critics (opus). Delivery mode: self-read. Contextual critics: none triggered (tests changed with the source; under 10 files and 500 lines; no manifest, UI or module-structure change).
**Considered overrides:** no prior overrides matched this diff.
**Agent reports:** returned as messages (the session's scratch directory held copies); this branch lands only its own review record, so the per-critic files are not committed.

## 🔴 Must Fix

None.

## 🟡 Must Address

| # | Finding | Source | Severity | Location | Status |
|---|---|---|---|---|---|
| A1 | Committed as 100644: every documented direct run exits 126 | api-consistency F1 | Inconsistent | `scripts/approval-reask-scan.sh` (mode) | Fixed at 05f5a96e (100755; a bats case runs `"$SCAN" --help` directly) |
| A2 | Research doc points to a health-check result section 6 did not hold | fact-check claim 9 | Incorrect (doc) | research doc :46 | Fixed at 05f5a96e (section 6 records it) |
| A3 | A `merge-` heading the slug regex rejects was dropped silently and the chain paired across it (H2) | security 1 | Low | `scripts/approval-reask-scan.sh` main loop | Fixed at 05f5a96e (named as cannot-tell, chains for matching stems end; bats case) |
| A4 | merge-tree stderr discarded and exit 0 trusted, unlike the gate's R6 rule | security 2 | Low | `classify` merge-tree call | Fixed at 05f5a96e (any stderr: cannot-tell) |
| A5 | Answers-file index rebuilt per pair inside `$(check_answer)` (81% of a run) | performance 1 | Low | main loop | Fixed at 05f5a96e (`answers_index` once in the parent) |
| A6 | Floor import walk (~6 s) would repeat per pair inside `$(classify)` | performance 2 | Low | `classify` floor loop | Fixed at 05f5a96e (`floorclass` runs in the main shell) |
| A7 | Header: M wording, TIP: fallback, cannot-tell order and reasons, exit-1 list; comments on config pairs and merge-tree records | fact-check 4, 15, 17, 21, 23, 24 | Mostly accurate / Incorrect (comment) | header, :87, :154 | Fixed at 05f5a96e |

## 🟢 Consider

| # | Finding | Source | Location | Status |
|---|---|---|---|---|
| C1 | Missing questions file message named the file twice with the lib's word "absent" | api F2 | file loop | Fixed at 05f5a96e |
| C2 | `--since=DATE` rejected | api F3 | option loop | Fixed at 05f5a96e |
| C3 | T1/T2 field contents only in a comment; research doc sample abridged | api F5 | header; research doc §3 | Fixed at 05f5a96e |
| C4 | "D6" collides with plan D6 (`scripts/d6.sh`) | api F6 | header | Fixed at 05f5a96e ("the carry's D6 rule") |
| C5 | UNION_LOGS membership by joined-string substring | security 3 | `classify` | Fixed at 05f5a96e (per element, as gate_merge) |
| C6 | "About 5 s" credits archive size | performance 3 | research doc §3 | Fixed at 05f5a96e |
| C7 | Research doc cites section 4 for refusals spread over 4-6 | fact-check 1 | research doc §1 | Fixed at 05f5a96e |
| C8 | Usage-error wording differs from siblings; `--` not accepted | api F7, F8 | option loop | Open (optional; REPO now named in the not-a-repository message) |
| C9 | Plain-git reads in REPO honour REPO-local config and grafts | security 4 | several | Accepted: out of scope under constraint S1 (no write path) |
| C10 | Guide not written (guides/README.md off Paths:) | api F9 | research doc §5 | Owner question in the research doc and the marker |

## ⏭️ Skipped Core Critics

None.

## 🧩 Composition check

No multi-source co-located clusters qualified (security 1 and the fact-check's claim 17 both touch cannot-tell, but each states its own mechanism: distinct defects).

**Status (pass 1):** 0 red, 7 amber (all fixed), 10 consider (8 fixed, 1 accepted, 1 owner question). Single-sample review; absence of findings is not an attestation.
