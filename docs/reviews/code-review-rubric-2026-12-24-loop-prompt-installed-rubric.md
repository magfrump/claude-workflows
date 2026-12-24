Commit: a6be1214
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** fix/loop-prompt-installed-rubric, 4e7d61e5..a6be1214 (the whole branch) | **Reviewed:** 2026-12-24 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

The loop ended on pass 3 of 3 by exit 3 (the last pass's findings are fixed). Its two findings were wording in the research doc, fixed in e5d3a0f7, which no pass read; the drift check over that commit gave two Low "unverified claim" notes, both already settled by pass 3's executed checks (fact-check 1 and 16). A4 is acknowledged, not fixed. Rows from passes 1 and 2 cite those passes' reports, which are in git history at f70833eb and a6be1214.

Every review agent was given its installed skill file under `/home/node/.claude/skills/`. The severity and closing rules used here are the installed `rubric.md`'s.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The transcript count takes review agents that printed the prompt's text for build loops (research doc, "How often it happened") | Accuracy | Mostly Accurate | Fact-check 2b | for-author | — | Fixed | 557a84a8: the script counts only transcripts whose first message starts a loop; numbers redone |
| A2 | The prompt test claims to refuse every relative skill path but `./skills/…` and `$DIR/skills/…` pass (`test/scripts/build-loop-dispatch.bats:115`; research doc, "Plan") | Accuracy | Mostly Accurate | Fact-check 9 and 16, security-reviewer 2 | for-author | — | Fixed | 557a84a8: every skill path must be under `~/.claude/`; both spellings now fail the test |
| A3 | The drift-check line is missing from the rubric's format file, with no order against `Skill file:` (`workflows/review-fix-loop.md:180`) | API consistency | Inconsistent | api-consistency-reviewer 1 | for-author | — | Fixed | 557a84a8, reworded after the drift check |
| A4 | The loop's exit conditions, and the rubric links beside them, still come from the branch's `workflows/review-fix-loop.md` (`scripts/build-loop.sh:2489`, `skills/pr-prep/SKILL.md:20`) | Security | Medium | security-reviewer 1, api-consistency-reviewer 5 | for-author | L1242 | Acknowledged | Older than this branch, and the brief's criterion 5 leaves it alone. The research doc gives the cost of each answer, and the ready marker asks the cycle to file it. Revisit when a build loop's brief next changes `workflows/pr-prep.md` or `workflows/review-fix-loop.md` |
| A5 | The research doc says `rubric-check.sh` reads only a rubric's first lines (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`); it reads the whole file | Accuracy | Mostly Accurate | Fact-check 10 (3 of 3) | for-author | — | Fixed | 3ff3624f |
| A6 | "However it is spelled" and "any `skills/` path" claim more than the prompt test's pattern sees (`test/scripts/build-loop-dispatch.bats:115`, `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`); the same sentence says the drift-check test refuses any new offer of the checkout's script | Accuracy | Mostly Accurate | Fact-check 16, 26 (3 of 3) | for-author | — | Fixed | 3ff3624f |
| A7 | The installed path is said to be written the same way in skills and workflows (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:48`) | Accuracy | Mostly Accurate | Fact-check 13 (1 of 3) | for-author | — | Fixed | 3ff3624f |
| A8 | One of the 60 drift-check transcripts only quotes the command (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:22`) | Accuracy | Mostly Accurate | Fact-check 7 (1 of 3) | for-author | — | Fixed | 3ff3624f |
| A9 | "However it is spelled" in a commit message | Accuracy | Mostly Accurate | Fact-check 32 (2 of 3) | for-author | — | Accepted-immutable | Commit 557a84a8's message; 3ff3624f's message corrects it |
| A10 | The drift-check test is said to refuse "any change" to the new paragraph; its last clause is not pinned (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`) | Accuracy | Mostly Accurate | Fact-check 16 (pass 3, 3 of 3) | for-author | — | Fixed | e5d3a0f7 |
| A11 | "Two texts" hand a loop its branch's copy; there are three (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:4`) | Accuracy | Mostly Accurate | Fact-check 1 (pass 3, 1 of 3) | for-author | — | Fixed | e5d3a0f7 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The chat place for `Skill file:` is under the scope summary; draft-review has it under Coverage and Escalations | api-consistency-reviewer 2 | Minor | for-author | — | Acknowledged: it mirrors the rubric's place, and keeps the empty-scan sentence correct |
| C2 | The prompt's "if it does not exist" is about one file, the rule it names about a whole skill | api-consistency-reviewer 3 | Minor | for-author | — | Fixed (557a84a8) |
| C3 | "Drift check" also names a dev-cycle check | api-consistency-reviewer 4 | Informational | for-author | — | Fixed (557a84a8): "Fix-commit drift check" |
| C4 | `lite-review.py` reads its diff through the branch's git attributes | security-reviewer 3 | Informational | for-author | — | Acknowledged: outside the brief; listed in the research doc, "For the dev cycle". Nothing is hidden today |
| C5 | No rubric line for a drift check that ran and failed | security-reviewer 4 | Informational | for-author | — | Fixed (557a84a8) |
| C6 | The skill's "No installed copy" rule is not in the installed release yet | security-reviewer 5, Fact-check 14 | Informational | for-orchestrator-synthesis | — | Acknowledged: the prompt holds the essential rule itself; the next release carries the section |
| C7 | The eight single changes tried were not listed | Fact-check 10b | Low | for-author | — | Fixed (557a84a8) |
| C8 | A drift check whose reply did not parse is "not done", though its printed reply may hold findings | api-consistency-reviewer 1, performance-reviewer 1 (pass 2) | Minor | for-author | — | Fixed (3ff3624f) |
| C9 | The drift-check line does not name the range it is about | api-consistency-reviewer 2 (pass 2) | Minor | for-author | — | Fixed (3ff3624f): one line for each range |
| C10 | pr-prep's pointer leaves out the failed run | api-consistency-reviewer 3 (pass 2) | Informational | for-author | — | Fixed (3ff3624f) |
| C11 | A drift check over an empty range exits 0 and gets no line | security-reviewer 1 (pass 2) | Informational | for-author | — | Fixed (3ff3624f) |
| C12 | The new prompt test repeats its neighbour's fixture | performance-reviewer 2 (pass 2) | Informational | for-author | — | Acknowledged: under 2 s, and a test of its own names its failure |
| C13 | `lite-review.py` prints `FINDINGS: NONE` for a refusal that contains the word "FINDINGS" | Submitted claim 35 (pass 2) | Informational | for-orchestrator-synthesis | — | Acknowledged: older than this branch; goes to the cycle with C4 |
| C14 | A new dated rubric copies the runs line and the marker lines, not a drift-check line | api-consistency-reviewer 1 (pass 3) | Informational | for-author | — | Acknowledged: a build loop's rubric keeps its name, and the older file keeps the line. Add it when `rubric.md` is next opened |
| C15 | A fix range refused for size skips the drift check, though the fix commits alone would fit | performance-reviewer 1 (pass 3) | Informational | for-author | — | Acknowledged: older than this branch, and the full pass still runs. Goes to the cycle with C4 |

---

## ↩️ Considered Overrides

Scan: pre-filter, 321 of 1165 rows

| Log row | Prior decision | Bears on |
|---|---|---|
| L1242 (2026-12-23, `fix/review-loop-exit-texts`) | Deferred: the ready line names the exit conditions but not the cap gate's decision | A4: the same line, a different gap |
| L1077 (2026-11-26, `feat/code-review-every-pass`) | The runs line's grammar is stated in about six places | A3: the drift-check line is described in one place and pointed to from the format |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| `--start` and `--prompt` both print the installed-rubric rule, and the new test fails on the old prompt | ✅ Confirmed | `scripts/build-loop.sh:2479` — "Take the rules that judge your work"; FC claims 17, 21 and 22 (executed) | Fact-check | for-orchestrator-synthesis |
| Putting back the old text of the prompt, either workflow or the chat format fails a test | ✅ Confirmed | FC claim 17 (executed) | Fact-check | for-orchestrator-synthesis |
| A failed `lite-review.py` call exits non-zero (stub `claude`; a clean exit does not prove a full check) | ✅ Confirmed | `scripts/lite-review.py:317` — "if env.get(\"is_error\") or env.get(\"subtype\") != \"success\":"; FC claim 28 (executed) | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied on passes 2 and 3. Pass 1 skipped performance-reviewer (no content in its domain).

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `test/scripts/build-loop-dispatch.bats:115-117` | A2 (fact-check, security) | distinct defects: one defect, already stated whole |
| 2 | `scripts/build-loop.sh:2479-2489` | A4, C2, C6 | distinct defects: each names its own text and fix |
| 3 | `workflows/review-fix-loop.md:177-182` | A3, C3, C5, C8, C9, C11, C15 | distinct defects: place, name, range and the runs one line covers |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
