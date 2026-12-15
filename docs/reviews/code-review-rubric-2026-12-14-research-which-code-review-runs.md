Commit: 02f2e135
Fact-check runs: 1
# Code Review Rubric

**Scope:** research/which-code-review-runs, main...HEAD (full branch; loop pass 1, no prior rubric) | **Reviewed:** 2026-12-14 | **Status: 🟡 CONDITIONAL PASS** — 7 amber item(s) awaiting resolution or justification

Delivery mode: self-read (one new 109-line markdown file). Reports: `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-i1.md` (k=1), `docs/reviews/security-review-2026-12-14-which-code-review-runs.md`.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | "The built-in sits next to it in the registry as `ultrareview` and `security-review`" is wrong: those are separate commands; under `--safe-mode` the built-in `code-review` has its own entry (`docs/working/research-2026-12-15-which-code-review-runs.md:73`) | Docs | Incorrect (doc) | Fact-check claim 18 | for-author | — | 🟡 Open | — |
| A2 | Rubric path named in "Review passes in this unit" breaks the naming rule (review date + branch slug): should be `code-review-rubric-2026-12-14-research-which-code-review-runs.md` (`:103`) | Docs | Incorrect (doc) | Fact-check claim 24a | for-author | — | 🟡 Open | — |
| A3 | Motive line calls the roadmap item a Now item; it now sits under In flight (`:5`) | Docs | Mostly Accurate | Fact-check claim 1 | for-author | — | 🟡 Open | — |
| A4 | The symlink is the skills directory (`~/.claude/skills` → `/opt/claude-workflows/skills`), not SKILL.md (`:11`) | Docs | Mostly Accurate | Fact-check claim 3 | for-author | — | 🟡 Open | — |
| A5 | Built-in prompt is 6,912 UTF-8 bytes; 7,147 is the JSON-encoded block length (`:16`) | Docs | Mostly Accurate | Fact-check claim 7 | for-author | — | 🟡 Open | — |
| A6 | Only `workflows/pr-prep.md` (lines 181, 259) writes `/code-review --loop-pass`; `review-fix-loop.md:8` only says the skill owns the flag (`:18`) | Docs | Mostly Accurate | Fact-check claim 9a | for-author | — | 🟡 Open | — |
| A7 | One grep match (`docs/failure-patterns.md:76`) is a delimiter table row, not mounts/headless auth (`:87`) | Docs | Mostly Accurate | Fact-check claim 22 | for-author | — | 🟡 Open | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "This loop's review passes loaded the harness skill" was written before the passes ran; confirm from each pass's Skill tool result (`:18`, `:103`) | Fact-check claim 24b | Unverifiable | for-author | — | 🟢 Open |
| C2 | Probe script fails with a relative OUTDIR (it `cd`s before writing output) | security-reviewer F1 | Informational | for-author | — | 🟢 Open |
| C3 | Probe script never removes its temp dir; `mktemp` runs before the mode check, so a bad mode leaks a dir | security-reviewer F2 | Informational | for-author | — | 🟢 Open |
| C4 | Verdict broader than the probes: no project-level `.claude/skills/code-review` or `.claude/commands/code-review.md` was present; narrow the claim to the conditions probed so A3's closure is not read as settling precedence for review gates (H1) | security-reviewer F3 | Informational | for-author | — | 🟢 Open |
| C5 | Typed/baseline runs use `--tools ""` in a non-empty cwd (the throwaway repo); say why (fair token comparison, constant content) | security-reviewer F4 | Informational | for-author | — | 🟢 Open |
| C6 | Doc omits observations the evidence shows: the built-in ran as a forked agent under safe mode; the typed run's model wrote fake tool calls as text and invented a docstring | Fact-check scope notes | Informational | for-author | — | 🟢 Open |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

None claimed on a loop pass (endorsement verification runs on the terminal pass).

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Stage 1.5: copy-only diff, no fact-check claim in domain | `git diff --stat main...HEAD`: 1 file, `docs/working/research-2026-12-15-which-code-review-runs.md`, 109 insertions; no logic, loop, query or dependency |
| api-consistency-reviewer | Stage 1.5: no public surface touched | Same diff; no exported symbol, schema, CLI flag or config key |

---

## 🧩 Composition check

No multi-source co-located clusters qualified. (Line 11 carries fact-check claim 3 and security F3, but both are 🟢-band, so the cluster has no 🔴/🟡 fragment.)
