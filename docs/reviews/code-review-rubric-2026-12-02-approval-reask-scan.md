Commit: 3fe73814
Loop closed at 3fe73814
Fact-check runs: 1, 3, 3, 3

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
| A2 | Research doc points to a health-check result section 6 did not hold | fact-check claim 9 | Incorrect (doc) | research doc :46 | Fixed at cff56621 (section 6 records the run at 3a663e0c; the final run is in this rubric's status) |
| A3 | A `merge-` heading the slug regex rejects was dropped silently and the chain paired across it (H2) | security 1 | Low | `scripts/approval-reask-scan.sh` main loop | Fixed at 05f5a96e (named as cannot-tell, chains for matching stems end; bats case) |
| A4 | merge-tree stderr discarded and exit 0 trusted, unlike the gate's R6 rule | security 2 | Low | `classify` merge-tree call | Fixed at 05f5a96e (any stderr: cannot-tell) |
| A5 | Answers-file index rebuilt per pair inside `$(check_answer)` (81% of a run) | performance 1 | Low | main loop | Fixed at 05f5a96e (`answers_index` once in the parent) |
| A6 | Floor import walk (~6 s) would repeat per pair inside `$(classify)` | performance 2 | Low | `classify` floor loop | Fixed at 05f5a96e (`floorclass` runs in the main shell) |
| A7 | Header: M wording, TIP: fallback, cannot-tell order and reasons, exit-1 list; comments on config pairs and merge-tree records | fact-check 4, 15, 17, 21, 23, 24 | Mostly accurate / Incorrect (comment) | header, :87, :154 | Fixed at cff56621 (partly at 05f5a96e; the merge-tree comment's new text, itself wrong, was corrected as A8) |
| A8 | Pass 2: merge-tree comment claimed a trailing empty record under `--no-messages`; header lacked two cannot-tell reasons, union-log's limit and the GIT_CONFIG_COUNT exit; gate_repo and config-pair comments; five research-doc wordings | pass-2 fact-check (k=3, all three replicates on the comment) | Incorrect (comment) / Mostly accurate | header, :79-92, :159; research doc | Fixed at cff56621 |
| A9 | Pass 2: a missing tip's reason named the heading prefix while the column printed the TIP: id; `--since` dropped entries with no real Opened: date unnamed (H2) | pass-2 api F1, F2 | Minor | main loop | Fixed at a37cf2e3 (bats case for the date) |
| A10 | Pass 2: the conflicted-paths handoff to floorclass was written unchecked, so a write error read as would-carry (H2) | pass-2 security 1 | Low | `classify` / `floorclass` | Fixed at 55d4e6b9 (checked write, path count, temp files cleared per pair) |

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
| C11 | Pass 2: research doc that is a directory passes the first-line numstat test | security 2 | `classify` | Fixed at 55d4e6b9 (not a blob: cannot-tell) |
| C12 | Pass 2: unread headings other than lower-case `merge-`, and mistyped stems, are not named | security 3 | ENTRY_AWK | Accepted: statistic only, conservative direction |
| C13 | Pass 2: check_answer rereads both questions files per pair (~1 s a run) | performance 1 | main loop | Accepted: reuses the gate's one answer rule (S3) |
| C14 | Pass 2: `[REPO]` positional, unread-heading column, usage line forms | api F3, F4, F5 | header | F4, F5 fixed at a37cf2e3; F3 accepted (brief criterion 2 names `[REPO]`) |
| C15 | Pass 3: "Nothing is written to REPO" is wrong at the mtime level: git freshens a REPO object or pack merge-tree re-creates | pass-3 fact-check (r1, by probe) | header, research doc §2 | Fixed at 4b616379 (wording narrowed; freshening accepted: no content written) |
| C16 | Pass 3: the missing-tip reason named the TIP: line when the heading SHA was looked up; header wording (perl, config file, cannot-tell list); rubric pass-1 count | pass-3 fact-check (r2, r3) | main loop, header | Fixed at 4b616379 (tipid) |
| C17 | Pass 3: `--since` help text; reasons for an unreal date, an unresolved tip, a merge-base error; quoted UNION_LOGS; no test for a TIP: line not extending the heading SHA | pass-3 api F1-F3, security F1-F2 | header, main loop | Fixed at 7ae1d1fc (bats case added) |
| C18 | Pass 4: header wording (whole D6 normalisation, object-format exit, pager, config pairs) | pass-4 fact-check | header | Fixed at 3fe73814 (comment-only) |
| C19 | Pass 4: `merge-base --all` errors read "no merge base" | pass-4 api F1 (Minor) | `classify` | Accepted: reason text only, needs a broken object store; class, counts and exit unchanged |
| C20 | Pass 4: the date reason omits the value read; an empty Opened: field shifts the tab-split record so the TIP: line is ignored; realday forks `date` per entry under `--since` | api F2, security F1, performance 1 (all Informational) | main loop, ENTRY_AWK | Accepted: each fails closed or costs ~0.15 s |

## ⏭️ Skipped Core Critics

None.

## 🧩 Composition check

No multi-source co-located clusters qualified (security 1 and the fact-check's claim 17 both touch cannot-tell, but each states its own mechanism: distinct defects).

**Status (pass 1):** 0 red, 7 amber (all fixed), 10 consider (7 fixed, 1 open, 1 accepted, 1 owner question); A7 completed by A8 in pass 2. Single-sample review; absence of findings is not an attestation.

**Pass 2** (final confirming pass, full branch at 1ae7e847/cff56621, fact-check k=3: 36, 33 and 41 claims; one Incorrect common to all three): 0 red, 3 amber (A8-A10, fixed), 4 consider (C11-C14). Not clean, so a further full-branch pass follows.

**Pass 3** (full branch at bcd373ac/4b616379, fact-check k=3: 28, 31, 32 claims; critics at 4b616379): 0 red; findings C15-C17 fixed at 4b616379 and 7ae1d1fc. Not clean.

**Pass 4** (final confirming pass, full branch at 7ae1d1fc/3fe73814, fact-check k=3: 30, 35, 22 claims, 0 Incorrect; critics at 3fe73814): 0 red, 0 amber; C18 fixed (comment-only), C19 and C20 accepted. Clean: loop closed at 3fe73814. Health check: "All checks passed." (exit 0) at 7ae1d1fc, the last code change; the run at the final change is in the marker. Single-model review; absence of findings is not an attestation.
