Commit: b0a2db01
Fact-check runs: 1
# Code Review Rubric

**Scope:** `research/remembered-go-ahead-probe`, full branch `main...HEAD` (pass 1, `--loop-pass`) | **Reviewed:** 2026-12-14 | **Status: 🟡 PASSES WITH CONDITIONS**: 3 amber items, all fixed in the follow-up commit and awaiting the confirming pass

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

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

No rows this pass: the submitted endorsement claims (security-reviewer's two `route: code-fact-check` entries) are pending execution verification, because Stage 2.5 is skipped on a loop pass.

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
