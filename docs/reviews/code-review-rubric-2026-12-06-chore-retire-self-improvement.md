Commit: 36f4deee
Loop closed at 36f4deee
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** chore/retire-self-improvement, full branch d077d614...36f4deee (pass 3 of 3, the final confirming pass, k=3, full panel; 6 commits; 33 files deleted, 10,764 lines; 27 files edited, ~350 lines; size cap waived by Q-423 [2]) | **Reviewed:** 2026-12-06 | **Status: 🟡 CONDITIONAL PASS** — 0 red at the cap (iteration 3 of 3). Pass 1's 7 and pass 2's 6 amber items are fixed and confirmed by pass 3. Pass 3's 6 amber items (all comments or docs, no behaviour) ship open as Acknowledged with author notes: review-fix loop exit condition 2, ship with documented known issues. Health check at 36f4deee: exit 0, "All checks passed."

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

No red items. Every fact-check Incorrect is in a comment or doc (amber under tier policy T, decision 031); no critic raised a behavioural red.

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand. Each must carry a resolution or a **qualifying author note** (a discoverable TODO or
a concrete revisit trigger).

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `workflows/divergent-design.md:346` names the multi-round context as what selects Path C; with the SI loop gone no live run has it, contradicting :319/:341 (a build loop is Path C) — a build loop reading it literally could prompt and hang | API Consistency / Docs | Inconsistent (High) | api-consistency-reviewer + fact-check Claim 36 + tech-debt #1 | for-author | — | Fixed | Fixed: :346 now says Path C is chosen because no human is present; the multi-round context only adds the round claim. |
| A2 | `scripts/health-check.sh:482-484` gives the retired loop as the reason for skipping `.claude/`; the loop never used `.claude/worktrees/` (Claude Code's own agent worktrees do), so a reader could drop a still-needed skip | Docs (gate code comment) | Incorrect (high) | fact-check Claim 24 + api-consistency #3 + architecture #5 + tech-debt #5 | for-author | — | Fixed | Fixed: comment names Claude Code agent worktrees as the reason; the loop used .claude/wt-*. |
| A3 | `CLAUDE.md:10` least-access ladder has no rung for account MCP connectors (`--strict-mcp-config`; they survive `--tools ""`, per `test/skills/generate-reports.bash:81-83`) or user settings/hooks (`--restricted --safe-mode`); also no rung for Bash offered but denied | Security | Medium (Low confidence) | security-reviewer #1 + fact-check Claim 5 | for-author | — | Fixed | Fixed: rule adds the --strict-mcp-config and --restricted --safe-mode clause and the Bash rung; lite-review.py lacking the flag is filed in the research doc "For the dev cycle" (needs a live auth check). |
| A4 | `CLAUDE.md:10` envelope clause: generate-reports' stream-json mode reads `is_error` only and also fails on exit code; `scripts/lite-review.py:38` docstring still says `num_turns` | Docs | Mostly accurate | fact-check Claim 6 + api-consistency #2 | for-author | — | Fixed | Fixed: envelope clause reads "is_error, plus subtype where it is read, never by its exit code alone"; lite-review.py docstring says subtype. |
| A5 | `.shellcheckrc:9-10`: the docs/reviews probes' paths have not moved; they fail for the same cwd-resolution reason as cc-push | Docs | Incorrect (high) | fact-check Claim 2 | for-author | — | Fixed | Fixed: reason is cwd resolution of script-relative paths plus one run-time path. |
| A6 | `docs/thoughts/code-review-evaluation-state.md:385`: the rubric-selection bug was fixed 2026-07-30 (a9fa0ba6), not at the removal | Docs | Incorrect (high) | fact-check Claim 9 | for-author | — | Fixed | Fixed: names a9fa0ba6 (2026-07-30) as the fix. |
| A7 | Research doc line 26 attributes part of the 10,764 total to bats growth; the real reconciliation is 10,627 − 146 + 266 + 17. Row 93's "Q-350 R4 [1]" means "keep risk R4"; the retire request is Q-350's "Plus:" item | Docs | Incorrect / Mostly accurate | fact-check Claims 11, 7 | for-author | — | Fixed | Fixed: research doc reconciliation and row 93 citation ("Q-350, its Plus: item") corrected. |
| A8 | `scripts/hermeticity/adapters/README.md:69-70` and `bash.json:29` call `search_dirs` "only the fallback"; `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:584-600`) searches every reference's basename there and adds the matches (introduced by the pass-1 fix) | Docs | Incorrect (high) | pass 2: fact-check r3 + api-consistency #1 + architecture #1 + security #2 + tech-debt #1 | for-author | — | Fixed | Fixed: both now say the lookup is additive, applies to every reference and widens every suite's closure. |
| A9 | Research doc :20 says CLAUDE.md line 10 is section 4's wording "verbatim"; sweep-table counts for global-instructions/CLAUDE.md and sandbox-tool-map.md are pre-edit; lint count 139 with the python adapter | Docs | Stale / Mostly accurate | pass 2: fact-check r1, r2, r3 | for-author | — | Fixed | Fixed: wording, before/after counts and 139 (138 bash, 1 python). |
| A10 | `CLAUDE.md:10` reads as if both named callers comply, but `scripts/lite-review.py` lacks `--strict-mcp-config`; the list is of live callers (runs/review-arms/ host harnesses also call claude -p) | Security / Docs | Mostly accurate; Informational | pass 2: fact-check r1, r2 + security #3 + api-consistency #2 + architecture #4 | for-author | — | Fixed | Fixed in text ("live ones", "lite-review.py does not pass it yet"). Adding the flag is a follow-up with a revisit trigger: the next change to lite-review.py's argv, or the roadmap Idea the marker asks the cycle to file. |
| A11 | `.shellcheckrc` examples read as exhaustive (18 live scripts and two suites emit SC1091 the same way) | Docs | Mostly accurate | pass 2: fact-check r2, r3 | for-author | — | Fixed | Fixed: "for example", scripts/, hooks/, test/skills/, and "a probe, two bats suites". |
| A12 | Row 93: "two of its twenty jobs" is three rows (O, Q, S) forming two use cases; the --bare lesson is row 37's, not row 24's | Docs | Mostly accurate | pass 2: fact-check r1, r2, r3 | for-author | — | Fixed | Fixed in the row. |
| A13 | `guides/cross-project-setup.md:45`: `docs/working/hypothesis-log.md` is gitignored and untracked (since a6d7f698, 2026-05-18), not "kept" | Docs | Mostly accurate | pass 2: fact-check r1, r2, r3 + tech-debt #6 | for-author | — | Fixed | Fixed: only the backlog is listed as kept. |
| A14 | `scripts/hermeticity/adapters/README.md:50-53` and `bash.json:24` (lines the branch did not change) still call `search_dirs` "the fallback"; the branch's own lines at README:69-73 and bash.json:29 now say "additive", so each file contradicts itself (the lint docstring `scripts/hermeticity-lint:569` too, outside the diff) | Docs | Incorrect (high) | pass 3: fact-check r1+r2+r3 Claim 1 + api-consistency #1 + architecture #1 + security #2 + tech-debt A | for-author | — | Acknowledged | Revisit trigger: the next commit that edits this file, or the cleanup roadmap item the handoff marker asks the dev cycle to file ("hermeticity adapter and spike-doc wording after the self-improvement removal"). Ships open because the loop is at its cap (iteration 3 of 3) and the finding changes no behaviour. The fix is two phrases ("and also searches"); the newer lines are the correct ones. |
| A15 | `test/hermeticity-lint.bats:897` and the research doc :135, :139 cite FP-023 for a bare `! grep`; that pattern is FP-168 (`docs/failure-patterns.md:310`); FP-023 is `run !` without a version floor | Docs (test comment) | Incorrect (high) | pass 3: fact-check r3 Claim 2 | for-author | — | Acknowledged | Revisit trigger: the next commit that edits this file, or the cleanup roadmap item the handoff marker asks the dev cycle to file ("hermeticity adapter and spike-doc wording after the self-improvement removal"). Ships open because the loop is at its cap (iteration 3 of 3) and the finding changes no behaviour. The check itself is correct and armed; only the label is wrong. |
| A16 | `scripts/hermeticity/adapters/README.md:68` says the generator holds "two live `claude -p`"; one now (`test/skills/generate-reports.bash:286`); pre-existing sentence the branch re-wrapped | Docs | Stale | pass 3: fact-check r1+r2+r3 Claim 3 | for-author | — | Acknowledged | Revisit trigger: the next commit that edits this file, or the cleanup roadmap item the handoff marker asks the dev cycle to file ("hermeticity adapter and spike-doc wording after the self-improvement removal"). Ships open because the loop is at its cap (iteration 3 of 3) and the finding changes no behaviour. |
| A17 | `docs/spikes/invocation-logger-hook-point.md:29` says `si-morning-summary.sh` "consumes" the METRIC rows; the branch's own lines 19-20 and 57 say it was removed | Docs | Stale | pass 3: fact-check r1 Claim 4 | for-author | — | Acknowledged | Revisit trigger: the next commit that edits this file, or the cleanup roadmap item the handoff marker asks the dev cycle to file ("hermeticity adapter and spike-doc wording after the self-improvement removal"). Ships open because the loop is at its cap (iteration 3 of 3) and the finding changes no behaviour. |
| A18 | Research doc :20-21 and :117-124 list pass 1's three CLAUDE.md additions, not pass 2's "live ones:" and "(lite-review.py does not pass it yet)" | Docs | Mostly accurate | pass 3: fact-check r1 Claim 5 | for-author | — | Acknowledged | Revisit trigger: the next edit to this research doc; the CLAUDE.md line itself is the source of truth and the marker body names both additions. Ships open at the cap. |
| A19 | Row 93's "~10,600-line deletion" is the 2026-12-03 estimate; the branch deletes 10,764 | Docs | Mostly accurate | pass 3: fact-check r3 Claim 6 | for-author | — | Acknowledged | Revisit trigger: the next edit to `docs/decisions/log.md` row 93; the "~" marks an estimate and the research doc carries the exact count. Ships open at the cap. |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `hooks/log-usage.sh:17`, `test/scripts/skill-paths.bats:3-4` omit `scripts/skill-usage-report.sh` as a skill-paths.sh user | fact-check Claim 21 + tech-debt #3 | Low | for-author | — | Fixed |
| C2 | `bash.json` `_search_dirs_comment` names only the generate-reports anchor; the dir also pulls `runner-contract.bash` into 66 eval suites' closures (+21% files, ~+0.5 s per whole-tree lint) | performance-reviewer | Informational | for-author | — | Fixed |
| C3 | `scripts/hermeticity/adapters/README.md:65-67` says enumerating helper dirs "does not work", which the new search dir appears to contradict | architecture-review #2 | Minor | for-author | — | Fixed |
| C4 | `scripts/lib/skill-paths.sh:86` `classify_skill_path` lost its only caller (`si-morning-summary.sh`) | architecture-review #1 | Minor | for-author | — | Deferred |
| C5 | `guides/cross-project-setup.md:45` still presents hypothesis-log/backlog as live infrastructure right under the "retired" line | tech-debt #6 | Low | for-author | — | Fixed |
| C6 | Stub-credit region widens with `test/skills`: top-level `PATH=` stub text in a script a suite only runs would count as a stub (no instance today) | security-reviewer #2 | Informational | for-author | — | Deferred |
| C7 | Headless rule is now prose only (no shared helper or test); a third caller would not be caught; `scripts/lite-review.py` lacks `--strict-mcp-config` (pre-existing, outside the diff) | architecture #3, tech-debt #4, security #1 | Informational | for-author | — | Deferred |
| C8 | Round-claim section in `workflows/divergent-design.md` (:344, :445, :459) now has no producer context; decide in the outcome-check port | tech-debt #1 | Medium (advisory) | for-author | — | Deferred |
| C9 | Kept `guides/subtraction-checklist.md` steps still reference the loop's hypothesis log and removed complexity warnings | tech-debt #2 | Medium (advisory) | for-author | — | Deferred |
| C10 | Basename lookup in `test/skills` lets a top-level stub there credit an unrelated same-basename reference (latent, no instance) | security-reviewer pass 2 #1 | Informational | for-author | — | Deferred |
| C11 | `.gitignore:15-19` comment says the deleted self-improvement.sh "writes" its round files (tense) | architecture-review pass 2 #3 | Informational | for-author | — | Won't-Fix (brief puts .gitignore lines out of scope) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `answers-2026-09-20` / 2026-09-21 | Run-id charset copied in `scripts/self-improvement.sh`, `scripts/archive-working-docs.sh`, `scripts/lib/si-morning-summary.sh` | (deferred) | duplication across loop scripts | Moot: this branch deletes all three copies. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The hermeticity anchors are non-vacuous and the new search dir only adds closure members | ✅ Confirmed | executed: closure of every tracked `.bats` under old and new adapter, all diffs additions; copy with `test/generate-reports.bats:41` PATH shim removed → new adapter exit 1, old exit 0 | fact-check Claims 14, 31 (executed) + security-reviewer (executed) | for-orchestrator-synthesis |
| Deletions list only intended paths and leave no live caller | ✅ Confirmed | `git diff --stat --diff-filter=D d077d614...HEAD` → 33 files, 10,764 lines, each on the research list; `git grep` of every deleted name → history only | fact-check Claims 10, 12, 13 (executed) + architecture-review | for-orchestrator-synthesis |
| Health check passes on the branch (fast and slow) | ✅ Confirmed | executed: `scripts/health-check.sh` exit 0, "All checks passed." | fact-check Claim 33 (executed) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran on all three passes; no skips applied. Pass 2 did not run Stage 2.5 (the security critic routed one endorsement claim) because its amber rows already sent the branch to another confirming pass, which runs it. Pass 3's security critic routed one endorsement claim (the three real-tree anchors pass at 36f4deee and the indirect one is non-vacuous); Stage 1's three pass-3 replicates had already executed exactly that at 36f4deee (anchors 3/3 ok; with `test/skills` removed from a copied adapter, the indirect anchor's grep fails), so its verdict is Verified from those reports, with no separate Stage 2.5 dispatch.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `CLAUDE.md:10` | FC-5, FC-6, security #1, api #2, arch #3 | distinct defects: each fragment states its own mechanism (connector rung, envelope fields, Bash rung, prose-only enforcement) |
| 2 | `scripts/health-check.sh:482-484` | FC-24, api #3, arch #5, tech-debt #5 | distinct defects: one defect, fully stated by each fragment (no unstated root) |
| 3 | `workflows/divergent-design.md:344-346` | FC-36, api #1, tech-debt #1 | distinct defects: :346 trigger (A1) vs round-claim dead section (C8) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.

Single-sample review; absence of findings is not an attestation.
