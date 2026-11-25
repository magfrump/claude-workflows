Commit: dbe5ea1b
Loop closed at dbe5ea1b

# Code Review Rubric

**Scope:** fix/restamp-test-strategy-reports, b54d9d30..dbe5ea1b (5 `.stamp` files, one harness line each; one research doc; no code) | **Reviewed:** 2026-11-25 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Iteration 1 of 3. Full scope at d476bca0: three code-fact-check replicates (opus, identical briefs), 14, 14 and 15 claims, no Incorrect and no Stale; two replicates rated the same two doc sentences Mostly accurate (A1, A2), the third Verified them. Fixed in dbe5ea1b. Re-review, incremental scope d476bca0..dbe5ea1b: one fact-check replicate (k=1), 8 claims, 7 Verified and 1 Unverifiable; A1 and A2 verified resolved, no new finding. Not run: a second full k=3 pass after dbe5ea1b, which changes four lines of the research doc and no stamp.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | none | | | | | | | |

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc said the tc-ts6 stamp and report "differ at each step"; their blobs differ at 956bb566, 577930d5^ and 1a0dd81c but are identical from 1a0dd81c to HEAD (`docs/working/research-2026-11-25-restamp-test-strategy-reports.md:60`) | Docs | Mostly accurate | Fact-check (2 of 3 replicates) | for-author | — | ✅ Fixed in dbe5ea1b; the k=1 re-review verified it | The sentence now says tc-ts6 was regenerated at 0d51e240 and 1a0dd81c and is unchanged since |
| A2 | The recurrence note said "no local branch holds an old-hash stamp other than these five", which can be read as "no other branch"; main and two other branches hold the same five until this branch merges (`docs/working/research-2026-11-25-restamp-test-strategy-reports.md:154`) | Docs | Mostly accurate | Fact-check (2 of 3 replicates) | for-author | — | ✅ Fixed in dbe5ea1b; the k=1 re-review verified it | The note now names the three branches and the date of the survey |

---

## 🟢 Consider

Advisory findings. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | No reviewer could confirm the full health-check figures (exit 0 and 2949 `ok` before and after, the two outputs differing only by the 24 warning lines): the review brief barred running `scripts/health-check.sh`. The reviewers did reproduce the warning on a copy of b54d9d30 (two of them all 24 lines, by running the two test-strategy suites there) and found none on the branch | Fact-check (3 of 3 replicates, Unverifiable) | Low | for-orchestrator-synthesis | — | Acknowledged: the author ran the health check at b54d9d30 and at 822308de (research doc, Tests). Reopen if the health check run on this unit's merge prints a "changed since generation" line |
| C2 | The note in dbe5ea1b's commit body on the first pass's verdict counts cites review reports that are not in the repository | Fact-check (k=1 re-review, Unverifiable) | Low | for-orchestrator-synthesis | — | Fixed: this rubric's iteration paragraph records the counts |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

None claimed as categorical. What the reviewers did: each of the three recomputed the harness hash with each commit's own `_stamp_harness_hash` (e1fffa7c… at 8abd0b51^ and 956bb566; 2c1d5c13… at 8abd0b51, 846eee77, 1a0dd81c, HEAD and the live tree), compared blob ids of the five stamps and reports at 956bb566, 577930d5^, 1a0dd81c and b54d9d30 (identical), read the whole generator diff 956bb566..HEAD (only the grant's hunks), ran `check_report_stamp` on the six test-strategy stamps (exit 0, no warning) and counted 179 stamps in 23 skills, all on the current hash.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | No code, input handling or trust boundary in the diff | `git diff --stat b54d9d30..dbe5ea1b` lists five `test/skills/test-strategy/output/*.stamp` files (one hash line each) and one doc under `docs/working/`; no fact-check claim in the domain |
| performance-reviewer | No logic, loop, query or dependency change | same |
| api-consistency-reviewer | No public surface touched | same |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

## Fix-drift check

`scripts/lite-review.py --range d476bca0..dbe5ea1b --mode fix-drift`: 4 Low `unverified claim` findings, each a statement about something the diff does not show. All four were checked against the source and hold, so no edit followed: the runner defines `fixture_prompt` and is unchanged since 956bb566 (`git diff 956bb566 HEAD -- test/skills/test-strategy/runner.bash` is empty); the tc-ts6 stamp blob is `bed3d7641`, `a220ee1bd` and `6e5ecb5e3` at 956bb566, 577930d5^ and 1a0dd81c; the fixture is copied as `subject.<ext>` (`test/skills/generate-reports.bash:214-221`, `:272`); and of the 9 local branches, three hold the five old-hash stamps and five hold no stamps.

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
