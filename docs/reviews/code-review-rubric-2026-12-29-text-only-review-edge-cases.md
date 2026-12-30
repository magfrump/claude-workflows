Commit: b3000950
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...fix/text-only-review-edge-cases`, full branch, text-only at a40ebaab | **Reviewed:** 2026-12-29 | **Status: ✅ PASSES REVIEW** — no red; both ambers are about the branch's own records and are fixed. Single-sample review; absence of findings is not an attestation

One pass, which is the last: it raised no Must Fix finding, and its fixes touch only the branch's own records (`workflows/review-fix-loop.md`, "Text-only branches"). No pass read those fixes; the fix-commit drift check over b3000950..a40ebaab found nothing. `scripts/health-check.sh` passes on that tip.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The message of b3000950 says "Size: 18 code lines against main"; the size command prints 19 | Accuracy, own record | Incorrect (record only) | fact-check 1 | for-author | — | Fixed: a40ebaab gives the right count | The message itself is not rewritten: a build loop only adds commits |
| A2 | The research doc's list of places that say how to save output missed the `.png` screenshots of `skills/ui-visual-review/references/runtime-verification.md:33-34` | Accuracy, own record | Mostly accurate | fact-check 4 | for-author | — | Fixed: a40ebaab | Images still make the scope `full`, as before this branch |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The test pins the saved-output rule but not its "Say so in each agent's brief" (`test/skills/code-review-factcheck-replication.bats:329`), which is how the rule reaches the agent | api-consistency 1 | Minor | for-author | — | Deferred: override-log row |
| C2 | Stage 1.5 names the near-miss case that keeps both critics, and not the text-only case itself, which stands in "Text-only scope" (`skills/code-review/SKILL.md:871-872`) | api-consistency 2 | Informational | for-orchestrator-synthesis | — | Won't-Fix: override-log row |
| C3 | "The clean pass" could be misread as a clean second pass, after which no pass is due; removing the line then would cost the send-back exemption, not review (`workflows/review-fix-loop.md:87`) | fact-check 11, scope note | Verified, with a caveat | for-orchestrator-synthesis | — | Won't-Fix: override-log row |

---

## ↩️ Considered Overrides

Scan: pre-filter, 187 of 1205 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The scope command and condition 2 are the same as on main | ✅ Confirmed | `skills/code-review/SKILL.md:166-184`; "command identical: True \| condition 2 identical: True" | fact-check 5 (executed) | for-orchestrator-synthesis |
| Saved output as `.md` prints `text-only`; as `.log` or `.txt`, `full` | ✅ Confirmed | `skills/code-review/SKILL.md:201` — "a `.log` or `.txt` file makes the scope `full`" | fact-check 9 (executed) | for-orchestrator-synthesis |
| Each new rule has an assertion whose text is absent from both files at 01a51b2e | ✅ Confirmed | `test/skills/code-review-factcheck-replication.bats:329` — "Raw output that an agent saves for the branch to commit"; four strings searched in both old files, none found | fact-check 8 (executed) | for-orchestrator-synthesis |

The security critic marked one claim for a further check: that from the command to the end of the file the skill differs from main only by the two inserted passages. No separate check (Stage 2.5) was run for it: fact-check 5 had already executed the part that decides who gets the smaller review. The rest of the claim is pending execution verification and backs no row here.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | text-only scope | the scope command printed `text-only` at b3000950 |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
