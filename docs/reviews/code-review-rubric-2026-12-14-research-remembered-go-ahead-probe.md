Commit: e481dbc2
Fact-check runs: 1, 3
# Code Review Rubric

**Scope:** `research/remembered-go-ahead-probe`, full branch `main...HEAD` (pass 2, confirming, k=3) | **Reviewed:** 2026-12-14 | **Status: 🟡 PASSES WITH CONDITIONS**: 1 new amber item (A4), fixed in the follow-up commit and awaiting a further confirming pass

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

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

No rows this pass: pass 2 found an amber, so it was not terminal; security-reviewer's routed endorsement claims stay pending execution verification for the next confirming pass's Stage 2.5.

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
