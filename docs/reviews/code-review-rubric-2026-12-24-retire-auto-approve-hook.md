Commit: 71f3b57f
Fact-check runs: 1
# Code Review Rubric

**Scope:** chore/retire-auto-approve-hook, `main...HEAD`; pass 1 at 71f3b57f (full branch, `--loop-pass`, k=1) | **Reviewed:** 2026-12-24 | **Status: ✅ PASSES REVIEW** — every row closed; a confirming pass follows

Delivery mode: the shared block (diff without the deleted files' old lines) was given to every agent as one file to read whole, instead of pasted into each prompt.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Decision 023 amendment C says "the rest stands", but the record's "deep equality" and "strands the old entry" have been false since FP-161 (`docs/decisions/023-wire-hooks-from-the-image.md:179-180`) | Docs | Incorrect (doc-only) / Inconsistent | Fact-check claim 3, api-consistency 1, tech-debt D1 | for-author | — | ✅ Fixed in the pass 1 fix commit | The amendment names both |
| A2 | "two commands on two lines" is not why a command asks; a path outside the project is (research doc `:38`) | Docs | Incorrect (doc-only) | Fact-check claim 10 (executed) | for-author | — | ✅ Fixed in the pass 1 fix commit | |
| A3 | The guide calls the `Bash(*.credentials.json*)` rule the shell backstop "alone", against the wiring comment (`guides/bare-host-hook-wiring.md:212-213`) | Docs | Incorrect (doc-only) / Inconsistent | Fact-check claim 16, api-consistency 2 | for-author | — | ✅ Fixed in the pass 1 fix commit | |
| A4 | The wiring comment states issue #39344 as fact (`hooks/wiring.json:39-40`) | Docs | Stale | Fact-check claim 23 | for-author | — | ✅ Fixed in the pass 1 fix commit | The guard and two test files keep the wording; named under "For the dev cycle" |
| A5 | Research doc: `shfmt` was named in the README, not in the hook's tests | Docs | Mostly accurate | Fact-check claim 7 | for-author | — | ✅ Fixed in the pass 1 fix commit | |
| A6 | The merge drops our groups only under events the wiring carries, and drops a user's group that runs only files under the config dir's `hooks/` (research doc `:14`, `hooks/wiring.json:25-29`) | Docs | Mostly accurate / Minor | Fact-check claims 8 and 21, api-consistency 3 | for-author | — | ✅ Fixed in the pass 1 fix commit | |
| A7 | The old entry also stays when the merge could not run (research doc, guide `:221-223`) | Docs | Mostly accurate / Minor | Fact-check claim 13, api-consistency 4 | for-author | — | ✅ Fixed in the pass 1 fix commit | |
| A8 | What asks again includes an allowed command on a path outside the project (`guides/bare-host-hook-wiring.md:219-220`) | Docs | Mostly accurate | Fact-check claim 18 (executed) | for-author | — | ✅ Fixed in the pass 1 fix commit | |
| A9 | The bats comment says the fixture holds "the PreToolUse groups"; one of three is missing (`test/link-claude-home-wiring.bats:214`) | Tests | Mostly accurate | Fact-check claim 27 | for-author | — | ✅ Fixed in the pass 1 fix commit | |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The way back restores an approver matched to an old Claude Code (`docs/decisions/log.md:120`) | security 1 | Informational | for-author | — | Fixed: row 97 asks for the probes first; pre-mortem row 9 |
| C2 | The old entry can survive with its old file and go on approving (research doc `:62`) | security 2 | Informational | for-author | — | Fixed: guide, pre-mortem row 8 |
| C3 | The guide lost its only mention that an `Edit` deny misses some shell writes (`guides/bare-host-hook-wiring.md:212-223`) | security 3 | Informational | for-author | — | Fixed |
| C4 | The next image build also moves Claude Code to that day's latest (`devcontainer-config/Dockerfile:143`) | performance 1 | Low | for-orchestrator-synthesis | L110 (a Dockerfile edit invalidating later layers, Won't-Fix): same one-off cost | Fixed: said under "For the dev cycle" |
| C5 | Row 97 gives the hook's run time as if it were added wait | performance 2 | Informational | for-author | — | Fixed |
| C6 | A stranded entry costs one failed `bash` start per command, 4 ms | performance 3 | Informational | for-author | — | Fixed: the guide says to delete the entry |
| C7 | "nothing else used" `shfmt` was checked in this repo only (`docs/decisions/log.md:120`) | api-consistency 5 | Informational | for-orchestrator-synthesis | — | Fixed |
| C8 | The removal notice sits under "Known accepted gaps" (`guides/bare-host-hook-wiring.md:216-223`) | api-consistency 6 | Informational | for-author | — | Won't-Fix: override-log row |
| C9 | Row 53 still says "Revisit if"; Q-492 and roadmap ideas rest on the hook; the re-probe harness reads the deleted test file; #39344 in two test files (D2 to D5) | tech-debt | Informational | for-orchestrator-synthesis | — | Deferred: out of the brief's scope; listed under "For the dev cycle"; override-log row |
| C10 | Row 97's way-back condition is not printed by the digest (D6); the unmerged `feat/wiring-allowlist-b` loses its reason (D7) | tech-debt | Informational | for-author | — | Won't-Fix: override-log row |

---

## ↩️ Considered Overrides

Scan: pre-filter, 176 of 1165 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `review/q086` / 2026-09-28 (L110) | An edit high in the Dockerfile invalidates later layers | 🟢 → Won't-Fix | One-off cost on a cold path | Inherited; the version side effect is recorded (C4) |
| `integrate/q077-q078-q080` and `feat/hook-refuse-redirects` rows on the hook (L140, L141, L145, L146, L164 to L166) | Findings in the hook's own code | various | — | Moot: the hook is deleted |

---

## ✅ Confirmed Good

Written on the confirming pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `docs/decisions/023-wire-hooks-from-the-image.md:179-180` | claim 3, api-consistency 1, D1 | distinct defects: no, one defect each states whole |
| 2 | `guides/bare-host-hook-wiring.md:212-223` | claims 13, 16, 18, security 3, api-consistency 2, 4, 6 | distinct defects: each names its own sentence |
| 3 | `docs/decisions/log.md:120` | security 1, performance 2, api-consistency 5 | not qualifying: no 🔴 or 🟡 fragment |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
