Commit: 29bb984d
Loop-pass short-circuit: used at 21cae484
Fact-check runs: 1, 1, 1, 1

# Code Review Rubric: feat/reader-test-high-stakes-entries

**Scope:** pass 1 `git diff 1f326f56...21cae484` (full branch, `--loop-pass`); pass 2 `git diff 1f326f56...86a97f3e` (full branch, `--loop-pass`: widened from the delta because pass 1 short-circuited before any critic ran). Files: `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/working/research-2026-12-03-reader-test-high-stakes-entries.md`.
**Pass 1:** code-fact-check k=1 (23 claims: 19 Verified, 2 Mostly accurate, 2 Incorrect); short-circuited on the Incorrect skill line (behavioral: the cycle acts on the skill text).
**Pass 2:** code-fact-check k=1 (33 claims: 23 Verified, 8 Mostly accurate, 2 Incorrect); security, performance and API-consistency critics (opus), run in full (short-circuit already used). Delivery mode: inline-diff-only (one shared patch file). Contextual critics: none triggered (tests changed with the text; 3 files; no manifest, UI or module-structure change).
**Pass 3:** `--loop-pass`, delta `86a97f3e..d3fa218b` (partial scope, the rest of the branch labelled context only): code-fact-check k=1 (17 claims: 11 Verified, 4 Mostly accurate, 2 Incorrect; `--cycle-diff` acceptance of a new run folder verified by execution); security, performance and API-consistency critics in full (short-circuit already used).
**Pass 4:** `--loop-pass`, delta `d3fa218b..29bb984d` (partial scope, rest of the branch context only): code-fact-check k=1 (20 verdicts: 14 Verified, 3 Mostly accurate, 1 Stale, 1 Incorrect, 1 Unverifiable; the Incorrect and Stale are research-doc prose); security, performance and API-consistency critics in full.
**Considered overrides:** no prior overrides matched this diff.
**Agent reports:** returned as messages; this branch lands only its own review record, so the per-critic and fact-check files are not committed.
**Reviewed:** 2026-12-02 | **Status: 🔴 DOES NOT PASS** — no red open at 29bb984d; 4 amber items fixed at fb6b34ac, for the next pass to confirm

## 🔴 Must Fix

| # | Finding | Source | Severity | Location | Status |
|---|---|---|---|---|---|
| R1 | "Step 10's entries (settings faults) are never high stakes": step 10 also files `capped-STEM-N` keep-or-drop entries | pass-1 fact-check claims 20, 5b | Incorrect | `skills/dev-cycle/SKILL.md` step 9; research doc | Fixed at 370c184b; confirmed by pass-2 fact-check (27a) |
| R3 | Record-line list made `claims changed: ITEM` a standalone fourth outcome; df7d5b0d's message called it one shape | pass-3 fact-check 14, 17; API 2 | Incorrect | `skills/dev-cycle/SKILL.md` step 9 | Fixed at 4622e198 (three outcomes, pinned) |
| R2 | The run folder "lands with the iteration", but land step 1 stages only the cycle's own files and `--check-fix` ok paths, and `--check-fix` skips `docs/working/` | pass-2 fact-check 8b, 25; API 1; security 3 | Incorrect / Inconsistent / Medium | `skills/dev-cycle/SKILL.md` step 9, Rules own-files list | Fixed at df7d5b0d (named among the cycle's own files, .md only; test pin) |

## 🟡 Must Address

| # | Finding | Source | Severity | Location | Status |
|---|---|---|---|---|---|
| A1 | B10 paraphrase; step list missed 1b | pass-1 fact-check 1, 5a | Mostly accurate | research doc | Fixed at 370c184b |
| A2 | `rg` case-sensitive, no input named | pass-1 fact-check (annotation) | Verified (caveat) | step 9 | Fixed at 370c184b |
| A3 | A revision may reword or reorder option rows and loop text that `--check-answer` and loops act on by number | security 1 | Medium | step 9 revision sentence | Fixed at df7d5b0d (rows and loop text frozen; gloss above them; test pin) |
| A4 | Readers get loop-quoted text and tools with no evidence line; Rules list omits step 9 | security 2 | Medium | step 9; Rules first bullet | Fixed at df7d5b0d (readers read-only `Explore`; grader and verifier named in the Rules' list) |
| A5 | "The Rules' first line" cites a rule by position | API 2 | Inconsistent | step 9 | Fixed at df7d5b0d (quotes the line) |
| A6 | Cost modelled as a flat 250k per run; excludes the verifier; "75% more" unsound | performance 1 | Medium | research doc :35, :61, :73 | Fixed at df7d5b0d (lower bound, multi-entry unmeasured; 75% dropped) |
| A7 | No bound on a slow run that blocks the land and dispatch | performance 2 | Medium | step 9 | Fixed at df7d5b0d (30 minutes per subagent, then not run) |
| A8 | Constraints-doc entry reason too narrow; grep matches Q-325, Q-391 unlisted; step list gaps; S7 label; 26 lines not 28 | pass-2 fact-check 27b, 12b, others | Mostly accurate | research doc; step 9 | Fixed at df7d5b0d |
| A9 | Explore readers called read-only but keep Bash | pass-3 security 1; API 6 | Medium | step 9 | Fixed at 4622e198 (stated as no Edit or Write, Bash kept as the residual the after-session write check covers; S1) |
| A10 | The 30-minute bound was per subagent (about 90 minutes in series) and abandoned subagents were not stopped | pass-3 performance 1, 2; security 4 | Medium | step 9 | Fixed at 4622e198 (45 minutes for the whole run; stop by task ID) |
| A11 | Run folder added to the prose own-files list gave the term two meanings and claimed a section-8 check that does not run | pass-3 API 1 | Inconsistent | Rules, land step 1 | Fixed at 4622e198 (staged beside the own files in both staging sentences) |

| A12 | The 45-minute bound had no wakeup or background spawn, so nothing enforced it | pass-4 performance 1 | Medium | step 9 | Fixed at fb6b34ac (background spawn, task IDs, wakeup at 45 minutes) |
| A13 | Write check skipped on abandoned and failed runs; stop not confirmed | pass-4 security 1 | Medium | step 9 | Fixed at fb6b34ac (confirm ended; check on every exit; `writes:` on the record line) |
| A14 | Bash residual called covered; the check only detects writes, reads and `.git` unchecked | pass-4 security 2; fact-check 3, 8 | Medium / Mostly accurate | step 9; research D3 | Fixed at fb6b34ac (stated as detect-only, residual named) |
| A15 | Run folder in the staging sentence but not the write sentence | pass-4 API F1 | Inconsistent | Rules | Fixed at fb6b34ac |

## 🟢 Consider

| # | Finding | Source | Severity | Location | Status |
|---|---|---|---|---|---|
| C1 | Record line grammar underspecified; tokens and minutes not recorded | API 3; performance 3 | Minor / Low | step 9 | Fixed at df7d5b0d (one literal shape with FOLDER, tokens, minutes) |
| C2 | Run folder slug and date unsourced; same-day collision | API 4 | Minor | step 9 | Fixed at df7d5b0d (`qNNN-YYYY-MM-DD`, `date +%F`, `-2`) |
| C3 | Rules pointer reads as unconditional | API 5; pass-2 fact-check | Minor | Rules | Fixed at df7d5b0d |
| C4 | New citation forms point at the answer and the findings file loosely | API 6 | Informational | step 9 | Fixed at df7d5b0d |
| C5 | Claim-preservation list goes unchecked by a fresh grader, undisclosed | API 7 | Informational | step 9 | Fixed at df7d5b0d (disclosed in the findings header) |
| C9 | Removing an option vs frozen numbering undefined; glosses above frozen rows unlisted; loop text in table cells unnamed | pass-3 fact-check 12; security 2, 3; API 8 | Mostly accurate / Informational / Minor | step 9 | Fixed at 4622e198 |
| C10 | Folder name gave `q-NNN`; `-2` per run, not per collision; step-10 list paraphrased and missed `none-hard`; did-not-run lines carried no cost; `whose briefs` ambiguous | pass-3 API 3, 4, 5, 7, 9; fact-check 11, 15; performance 3 | Minor | step 9; Rules | Fixed at 4622e198 |
| C11 | Explore readers may not match the 250k baseline's conditions | pass-3 performance 4 | Informational | research doc | Fixed at 4622e198 (baseline named as general-purpose readers) |
| C12 | Record grammar: `(or ...)` inside code spans, no no-`;` rule; N and M undefined for abandoned runs; M omitted the orchestrator's time | pass-4 API F2, F3; performance 2, 3; fact-check 14 | Minor / Low | step 9 | Fixed at fb6b34ac |
| C13 | Research doc: section 8 reason wrong; pre-mortem 2 stale; "at least 1M" unsupported | pass-4 fact-check 1b, 5; performance 4 | Incorrect / Stale / Low | research doc | Fixed at fb6b34ac |
| C14 | "own files to the scripts"; an answer naming a struck row | pass-4 API F4; security 4 | Informational | step 9 | Fixed at fb6b34ac |
| C15 | Run-folder files land with no mode or blob check in `cycle_rules` | pass-4 security 3 | Informational | `scripts/build-loop.sh` | Open: gate code, out of this brief's scope; a separate brief with a live-verify trailer |
| C16 | "task ID" vs reader-testing's "agent ID"; Q-278 reader type unverifiable | pass-4 API F5; fact-check 2 | Informational / Unverifiable | step 9; research doc | Open: accepted |
| C6 | Staged continuations grow input tokens faster than linearly | performance 4 | Low | step 9 | Open: folded into A6's "unmeasured" caveat; no change |
| C7 | Each run adds a run folder (~112K) | performance 5 | Informational | step 9 | Open: accepted |
| C8 | Keyword grep misses are silent (advisory) | security 4 | Informational | step 9 | Open: accepted; record line states each verdict |

## ↩️ Considered Overrides

No prior overrides matched this diff.

## ✅ Confirmed Good

None yet (✅ rows are terminal-pass output).

## ⏭️ Skipped Core Critics

Pass 1 only: security, performance and API-consistency critics, loop-pass short-circuit (behavioral red confirmed). Pass 2 ran all three.

## 🧩 Composition check

Pass 4: cluster at step 9's bound and exit sentences (performance 1, security 1): distinct defects, the wakeup and the write check, each fixed (A12, A13). Pass 3: cluster at step 9's bound sentence (performance 1, 2; security 4): distinct defects, each with its own fix (A10). Pass 2: cluster at `skills/dev-cycle/SKILL.md:1140-1141` (fact-check 8b, API 1, security 3, performance 5): distinct defects — all state the same complete mechanism (R2), nothing composed.
