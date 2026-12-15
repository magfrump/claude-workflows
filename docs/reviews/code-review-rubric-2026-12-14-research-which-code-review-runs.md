Commit: 885297cd
Loop closed at 885297cd
Fact-check runs: 1, 3, 3
# Code Review Rubric

**Scope:** research/which-code-review-runs, main...HEAD (full branch; pass 3 = confirming pass, iteration 3 of 3, k=3) | **Reviewed:** 2026-12-14 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Delivery mode: self-read. Pass 1 (loop pass, 02f2e135): `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-i1.md` (k=1), `docs/reviews/security-review-2026-12-14-which-code-review-runs.md`. Pass 2 (confirming, acf02de3): `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final.md` (merged k=3; replicates `-final-r1/2/3.md`), `docs/reviews/security-review-2026-12-14-which-code-review-runs-final.md`. Pass 3 (confirming, iteration 3, 885297cd): `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final2.md` (merged k=3; replicates `-final2-r1/2/3.md`), `docs/reviews/security-review-2026-12-14-which-code-review-runs-final2.md`.

Process note: the `Iteration N of 3` header the review-fix loop asks for was first written at iteration 3; passes 1 and 2 were iterations 1 and 2.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | "The built-in sits next to it in the registry as `ultrareview` and `security-review`" is wrong: those are separate commands; under `--safe-mode` the built-in `code-review` has its own entry (`docs/working/research-2026-12-15-which-code-review-runs.md:73`) | Docs | Incorrect (doc) | Fact-check claim 18 | for-author | — | Fixed (f37de4b8) | — |
| A2 | Rubric path named in "Review passes in this unit" breaks the naming rule (review date + branch slug): should be `code-review-rubric-2026-12-14-research-which-code-review-runs.md` (`:103`) | Docs | Incorrect (doc) | Fact-check claim 24a | for-author | — | Fixed (f37de4b8) | — |
| A3 | Motive line calls the roadmap item a Now item; it now sits under In flight (`:5`) | Docs | Mostly Accurate | Fact-check claim 1 | for-author | — | Fixed (f37de4b8) | — |
| A4 | The symlink is the skills directory (`~/.claude/skills` → `/opt/claude-workflows/skills`), not SKILL.md (`:11`) | Docs | Mostly Accurate | Fact-check claim 3 | for-author | — | Fixed (f37de4b8) | — |
| A5 | Built-in prompt is 6,912 UTF-8 bytes; 7,147 is the JSON-encoded block length (`:16`) | Docs | Mostly Accurate | Fact-check claim 7 | for-author | — | Fixed (f37de4b8) | — |
| A6 | Only `workflows/pr-prep.md` (lines 181, 259) writes `/code-review --loop-pass`; `review-fix-loop.md:8` only says the skill owns the flag (`:18`) | Docs | Mostly Accurate | Fact-check claim 9a | for-author | — | Fixed (f37de4b8) | — |
| A7 | One grep match (`docs/failure-patterns.md:76`) is a delimiter table row, not mounts/headless auth (`:87`) | Docs | Mostly Accurate | Fact-check claim 22 | for-author | — | Fixed (f37de4b8) | — |
| A8 | "The script is quoted as it ran" is not exact: the quoted usage comment lists `\| baseline`; the first three runs used a version without the `baseline` case (`research…:60`, `:32`) | Docs | Mostly Accurate | Fact-check k=3 (3/3) + security-reviewer | for-author | — | Acknowledged | Partly fixed in 885297cd (run order now stated); the comment-only residue re-fired as A10 (divergence: same finding after a fix). Revisit trigger: the same as A10's (the dev cycle adopting the probe as a recheck). |
| A9 | "108,918 JSON characters" depends on serialization (108,917-108,949); say about 108.9k (`:72`) | Docs | Mostly Accurate | Fact-check k=3 (2/3) | for-author | — | Acknowledged | Reworded to about 108.9k in 885297cd; the escaping residue re-fired as A11. Revisit trigger: the same as A11's (a check using the byte size as a discriminator). |
| A10 | Quoted usage comment lists `\| baseline`, which no saved script's comment had; executable lines match (`research…:32`, `:60`) | Docs | Mostly Accurate | Fact-check k=3 (3/3) | for-author | — | Acknowledged | Ships open: a comment-only gap; no executable line differs and the verdict does not rest on it. Revisit trigger: if the dev cycle adopts the probe as a recheck (the doc's "For the dev cycle" section), the script is rewritten then (C2, C3), and the quote is replaced with the new file. |
| A11 | "about 108.9k JSON characters" holds only with non-ASCII escaped; raw line is 106.7k (`:72`) | Docs | Mostly Accurate | Fact-check k=3 (1/3) | for-author | — | Acknowledged | Ships open: the figure only illustrates that the whole skill loaded; the base-directory line and the token delta are the discriminators. Revisit trigger: if a check ever uses this byte size as a discriminator, measure it then on raw UTF-8. |
| A12 | "This repo has no `.claude/skills/` or `.claude/commands/`": `/workspace` (parent of every worktree) has an empty, gitignored `.claude/commands/` (`:13`) | Docs | Mostly Accurate | Fact-check k=3 (1/3) + security-reviewer (pass 3) | for-author | — | Acknowledged | Ships open: the directory is empty, so the verdict holds. Revisit trigger: if any `code-review.*` appears under a `.claude/skills` or `.claude/commands` of `/workspace` or a worktree, the verdict no longer covers that checkout. |
| A13 | Commit messages f37de4b8 (C1) and 885297cd (A8) claim slightly more than they fixed | Docs | Mostly Accurate | Fact-check k=3 (2/3) | for-author | — | Accepted-immutable | Commits f37de4b8 and 885297cd: the build loop may only add commits, so these rubric rows (C1 carried to C8, A8 residue as A10) are the record. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "This loop's review passes loaded the harness skill" was written before the passes ran; confirm from each pass's Skill tool result (`:18`, `:103`) | Fact-check claim 24b | Unverifiable | for-author | — | Carried to C8 |
| C2 | Probe script fails with a relative OUTDIR (it `cd`s before writing output) | security-reviewer F1 | Informational | for-author | — | Acknowledged: noted in the doc (f37de4b8), script unchanged; see A10's revisit trigger |
| C3 | Probe script never removes its temp dir; `mktemp` runs before the mode check, so a bad mode leaks a dir | security-reviewer F2 | Informational | for-author | — | Acknowledged: noted in the doc (f37de4b8), script unchanged; see A10's revisit trigger |
| C4 | Verdict broader than the probes: no project-level `.claude/skills/code-review` or `.claude/commands/code-review.md` was present; narrow the claim to the conditions probed so A3's closure is not read as settling precedence for review gates (H1) | security-reviewer F3 | Informational | for-author | — | Fixed (f37de4b8) |
| C5 | Typed/baseline runs use `--tools ""` in a non-empty cwd (the throwaway repo); say why (fair token comparison, constant content) | security-reviewer F4 | Informational | for-author | — | Fixed (f37de4b8) |
| C6 | Doc omits observations the evidence shows: the built-in ran as a forked agent under safe mode; the typed run's model wrote fake tool calls as text and invented a docstring | Fact-check scope notes | Informational | for-author | — | Fixed (f37de4b8) |
| C7 | "For the dev cycle" line "Close A3 as 'harness wins on 2.1.347'" drops the verdict's scope (no project-level skill/command probed) (`:113`) | security-reviewer (pass 2) | Informational | for-author | — | Fixed (885297cd) |
| C8 | Each pass loaded the harness skill: Unverifiable from committed files; only the orchestrating session's Skill tool results show it (`:109`, `:20`) | Fact-check k=3 (3/3) | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: the doc now says the evidence is the session's Skill tool results (885297cd) |
| C9 | "Nothing was written into `~/.claude/` by hand": Unverifiable from files (`:28`) | Fact-check r2 | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |
| C10 | Commit f37de4b8 says it addresses C1, but C1 was answered by rewording, not evidence | Fact-check r1 | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |
| C11 | "An agent cannot type a slash command" is Unverifiable from files; the row's conclusion holds either way, since paths (a) and (b) both reach the harness skill (`:20`) | Fact-check r3 | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |
| C12 | Minor gaps: pr-prep.md :265-267 is a third `/code-review` mention not cited; one fake call in the typed run is a Read, not Bash | Fact-check r3 | Informational | for-author | — | 🟢 Open |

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

Pass 1: no multi-source co-located clusters qualified.

Pass 2: `docs/working/research-2026-12-15-which-code-review-runs.md:32-60`, fragments fact-check Claim 1 (A8) and security-reviewer finding 2. Disposition: distinct defects: no composed root, because both fragments state the same mechanism and fix in full.

Pass 3: `research…:13`, fragments fact-check Claim 3 (A12) and security-reviewer pass-3 finding. Disposition: distinct defects: no composed root, because both state the same mechanism in full. `research…:32-60`, fact-check Claim 1 (A10) alone, so a single source and not qualifying.
