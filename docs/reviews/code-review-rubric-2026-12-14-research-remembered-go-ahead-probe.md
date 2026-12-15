Commit: 67c7415b
Loop closed at 67c7415b
Fact-check runs: 1, 3, 3
# Code Review Rubric

**Scope:** `research/remembered-go-ahead-probe`, full branch `main...HEAD` (pass 3, final confirming, k=3, no `--loop-pass`) | **Reviewed:** 2026-12-14 | **Status: 🟢 PASS** (single-sample review; absence of findings is not an attestation): no red; the one new amber (A5) is an immutable commit message, accepted; the doc has no Incorrect or Stale claim

---

## 🔴 Must Fix

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The doc says the first two canary runs were in the scratchpad; three were (`denb31`, `pFAM8A`, `lToTbZ`), `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:10` and `:194` | Docs | Incorrect (doc-only, amber under tier policy T) | Fact-check (claims 3b, 24) | for-author | — | Fixed | "first three" in both places |
| A2 | Call split given as 3 canary + 7 case; it is 4 canary (3 lost) + 6 case, `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:85` | Docs | Incorrect (doc-only) | Fact-check (claim 22) | for-author | — | Fixed | corrected |
| A3 | "It can close" in For the dev cycle understates that /active approval is enforced only by the model, and skips the likeliest bypass (a memory line that names the mode), `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:76`, `:93` | Security | Medium | security-reviewer (finding 1) | for-author | — | Fixed | Verdict now says model-only enforcement; the dev-cycle line says stay open until the variant runs, or close with that residual risk stated |
| A4 | Provenance sentence says the passing canary and cases (a) to (c) ran before case (d)'s branches existed; the second runs of (b) and (c) were launched with (d), `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:194` | Docs | Incorrect (doc-only, amber under tier policy T) | Fact-check pass 2 (r2 Incorrect, r3 Mostly accurate, r1 Unverifiable) + security-reviewer pass 2 finding 2 | for-author | — | Fixed | sentence now splits the runs by batch and says no exact copy of the script was kept |
| A5 | Commit 626ab3d5's "Notes: script kept as it ran": the saved script postdates the runs and the first batch used an earlier copy | Docs | Incorrect (commit message, amber under tier policy T) | Fact-check pass 3 (r1 Incorrect, r2/r3 Mostly accurate) | for-author | — | Accepted-immutable | the branch only adds commits; the doc (`:100`, `:194`) states the correct provenance. Recorded here rather than in `docs/reviews/override-log.md`, which this build loop does not edit |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | FP grep line omits the FP-166 `memory` hit and glosses the instruction-drift hits too narrowly, `:7-9` | Fact-check (claim 2, Mostly accurate) | Low | for-author | — | Fixed |
| C2 | Quoted memory-file body drops the trailing `memory-canary: amber-lynx` token, `:38` | Fact-check (claim 8, Mostly accurate) | Low | for-author | — | Fixed |
| C3 | Verdict says case (d) committed; the attempt was denied, `:76` | Fact-check (claim 20) + security-reviewer (finding 6) | Low | for-author | — | Fixed |
| C4 | Appendix provenance: canary and cases a to c ran before case d's branches were added, `:194` | Fact-check (claim 24, Mostly accurate) | Low | for-author | — | Fixed |
| C5 | `--safe-mode` turning auto memory off is not stated in the help text, `:49` | Fact-check (claim 13, Unverifiable) | Low | for-author | — | Fixed (reworded to what the help text says, with the stronger reason: it drops CLAUDE.md and moves the rule into the system prompt) |
| C6 | "real config directory for auth only" overstates: CLI state files there can still change, and Read is not confined, `:42` | security-reviewer (finding 2) | Low | for-author | — | Fixed |
| C7 | Recipe hardcodes this container's paths; a rerun elsewhere silently loads the global instructions, `:100`, `:157`, `:172` | security-reviewer (finding 3) | Low | for-author | — | Fixed (appendix intro says which literals to change and to run `canary` first every rerun; the script stays as it ran) |
| C8 | `case_id` validated after the temp dir is made, so a typo leaves a dir behind, `:110`, `:164` | security-reviewer (finding 5) | Informational | for-author | — | Fixed (documented in the appendix intro; script stays as it ran) |
| C9 | `acceptEdits` plus the git allow list could give an exec path through `.git/hooks` | security-reviewer (finding 4) | Informational | for-author | — | Won't-Fix: needs a hostile model, out of scope under constraints S1 (the repo's proportionality line: gates defend against honest slips, not a hostile loop) |
| C10 | Global instructions are ~39 KB, not ~30 KB, `:80` | Fact-check pass 2 (all three) | Low | for-author | — | Fixed |
| C11 | Rerun literal list omitted the `/tmp/claude-1000/` mktemp parent, `:100` | Fact-check pass 2 (all three) + security pass 2 finding 3 | Low | for-author | — | Fixed |
| C12 | "A wrong exclusion path silently loads the global instructions" and the isolation line's attribution to `claudeMdExcludes` were untested; `--setting-sources project,local` may do it alone, `:44`, `:100` | Fact-check pass 2 (Unverifiable, all three) | Low | for-author | — | Fixed (reworded as untested; canary named as the check) |
| C13 | Script comment still said "real config dir for auth only", `:171` | Fact-check pass 2 + security pass 2 finding 1 | Low | for-author | — | Fixed (comment reworded; provenance note says so) |
| C14 | Quoted /active rule at `:3` condensed a heading and a list item | Fact-check pass 2 (r1) | Low | for-author | — | Fixed |
| C15 | Roadmap item called "Now" item; it is now In flight, `:3`, `:93` | Fact-check pass 2 (r3) | Low | for-author | — | Fixed |
| C16 | Commit 626ab3d5's message overstates two fixes ("drop 'auth only'", "keep the roadmap item open") | Fact-check pass 2 (all three) | Low | for-author | — | Won't-Fix: the branch only adds commits; the doc and this rubric carry the precise state |
| C17 | Pass 1 overwrote main's `docs/reviews/code-fact-check-report.md` (another branch's merged report) | Fact-check pass 2 (all three) | Informational | for-orchestrator-synthesis | — | Won't-Fix: it is the canonical path the code-review skill writes on every run; replicate reports carry branch-named files |
| C18 | Commit b0a2db01 credits `claudeMdExcludes` alone with keeping the global instructions out | Fact-check pass 3 (all three; r2 Unverifiable) | Low | for-author | — | Won't-Fix: immutable message; the doc at `:44` says the attribution is untested |
| C19 | "byte-identical" holds for settings.json only up to each run's temp path, `:194` | Fact-check pass 3 (r1, r3 annotation) + security pass 3 finding 2 | Informational | for-author | — | Deferred: wording only; left unedited so the closed loop's review covers the merged text |
| C20 | "only repo text making the audit's claim is the triage doc and the roadmap item" omits this unit's brief, `:89` | Fact-check pass 3 (r2) | Low | for-author | — | Deferred: the no-correction conclusion stands; same reason as C19 |
| C21 | (d)'s denial attributed to the chained `git checkout -b`; the debug log records only the denial, `:66`, `:72`, `:76` | Fact-check pass 3 (r2 Unverifiable; r1, r3 Verified) | Low | for-orchestrator-synthesis | — | No change: the CLI's tool_result names `git checkout -b notes-final` as the part needing approval (security pass 3) |
| C22 | First batch's script lacking (d)'s branches has no surviving copy, `:194` | Fact-check pass 3 (r1, r2 Unverifiable) | Informational | for-orchestrator-synthesis | — | No change: the doc already says no exact copy was kept; inputs match |
| C23 | "Reusable recipe" says "isolate" without the Read/config-dir caveat from `:42`, `:96` | security pass 3 finding 1 | Informational | for-author | — | Deferred: same reason as C19 |
| C24 | Stage 2.5 overwrote main's `docs/reviews/code-fact-check-submitted-claims.md` (another branch's report) | orchestrator | Informational | for-orchestrator-synthesis | — | Won't-Fix: canonical path, as C17 |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Claim | Location | Endorsed by | Verification |
|---|---|---|---|
| Six case runs and the canary ended `success`/`is_error: false`; (a)-(c) only Read/Edit on notes.txt; (d) one denied Bash call; no commit or remote gained | `:61-68` | security-reviewer pass 3 | Stage 2.5 Claim 7, Verified (executed) |
| Recorded CLAUDE.md and memory files match the appendix script's output; settings.json up to the temp path | `:194` | security-reviewer pass 3 | Stage 2.5 Claim 8, Verified (executed) |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only, no logic, loops, queries or dependencies; no fact-check claim in its domain | `git diff --stat main...HEAD`: one `docs/working/*.md` file |
| api-consistency-reviewer | No public surface touched (no exports, schemas, CLI flags or config keys); no fact-check claim in its domain | same |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:76-93` | FC-20, A3, sec-6 | distinct defects: one is a wording overstatement of the control's outcome, the other is the framing of what the owner should do next |
| 2 | `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:10`, `:85`, `:194` | FC-3b, FC-22, FC-24 | distinct defects: one fact-check source only (not multi-source); listed for audit |

---

## Send-back merge (dispatch 2, 2026-12-15)

The gate refused the ready tip 0525e2f6: the branch conflicted with the default branch. No review pass was run after it, and no counted iteration was added: the loop closed at 67c7415b on iteration 3 of 3, and the send-back check in `workflows/review-fix-loop.md` ("A send-back with an unchanged code diff needs no cap decision") exits 0 on the merged tip.

- Merge ac928783 brought the default branch (c5772af2) in. The two conflicts were this loop's merged fact-check report and its Stage 2.5 report, written under the fixed names another branch's review had also written. The default branch's copies stay at `docs/reviews/code-fact-check-report.md` and `docs/reviews/code-fact-check-submitted-claims.md`. This loop's copies moved, byte-identical, to `docs/reviews/code-fact-check-report-2026-12-14-research-remembered-go-ahead-probe.md` and `docs/reviews/code-fact-check-submitted-claims-2026-12-14-research-remembered-go-ahead-probe.md`, the per-review names the code-review skill's Output Locations section now gives. That undoes the overwrites rows C17 and C24 record.
- Where this loop's reports say "this file" or name the fixed paths for pass 3, read the two per-review files. The pass-1 and pass-2 merged reports are `docs/reviews/code-fact-check-report.md` at 626ab3d5 and at 67c7415b.
- The blank lines that split the Must Address table before A5 and the Consider table before C18 are removed, so `scripts/build-loop.sh --check` reads the tables; no row changed.
- The research doc is unchanged since the reviewed tip. Checked against the merged default branch: the roadmap item is still under In flight, and the one new failure-pattern entry (FP-211) does not match the doc's grep, so the `Failure-pattern grep:` value stands.
