Commit: 5e089c4a
Fact-check runs: 1, 3, 3
# Code Review Rubric

**Scope:** chore/retire-auto-approve-hook, `main...HEAD`; pass 1 at 71f3b57f (`--loop-pass`, k=1), pass 2 at 5e026a41 (confirming, k=3), pass 3 at 5e089c4a (confirming, k=3, the last), all on the full branch | **Reviewed:** 2026-12-24 | **Status: ✅ PASSES REVIEW** — every row closed. The loop ended after 3 of 3 passes on exit 3, "last pass's findings fixed". No closing line, because pass 3 raised one amber: its fix, one sentence of the research doc, and two notes under "For the dev cycle" were read by no pass

Delivery mode: the shared block (diff without the deleted files' old lines) was given to every agent as one file to read whole, instead of pasted into each prompt.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

Claim numbers are those of the pass that raised the row; the Confirmed Good rows cite pass 3's.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Decision 023 amendment C says "the rest stands", but the record's "deep equality" and "strands the old entry" have been false since FP-161 (`docs/decisions/023-wire-hooks-from-the-image.md:179-180`) | Docs | Incorrect (doc-only) / Inconsistent | Fact-check claim 3, api-consistency 1, tech-debt D1 | for-author | — | ✅ Fixed in 5e026a41 | The amendment names both |
| A2 (re-fired as A10) | "two commands on two lines" is not why a command asks; a path outside the project is (research doc `:38`) | Docs | Incorrect (doc-only) | Fact-check claim 10 (executed) | for-author | — | ✅ Fixed in 5e026a41 | |
| A3 | The guide calls the `Bash(*.credentials.json*)` rule the shell backstop "alone", against the wiring comment (`guides/bare-host-hook-wiring.md:212-213`) | Docs | Incorrect (doc-only) / Inconsistent | Fact-check claim 16, api-consistency 2 | for-author | — | ✅ Fixed in 5e026a41 | |
| A4 | The wiring comment states issue #39344 as fact (`hooks/wiring.json:39-40`) | Docs | Stale | Fact-check claim 23 | for-author | — | ✅ Fixed in 5e026a41 | The guard and two test files keep the wording; named under "For the dev cycle" |
| A5 | Research doc: `shfmt` was named in the README, not in the hook's tests | Docs | Mostly accurate | Fact-check claim 7 | for-author | — | ✅ Fixed in 5e026a41 | |
| A6 | The merge drops our groups only under events the wiring carries, and drops a user's group that runs only files under the config dir's `hooks/` (research doc `:14`, `hooks/wiring.json:25-29`) | Docs | Mostly accurate / Minor | Fact-check claims 8 and 21, api-consistency 3 | for-author | — | ✅ Fixed in 5e026a41 | |
| A7 | The old entry also stays when the merge could not run (research doc, guide `:221-223`) | Docs | Mostly accurate / Minor | Fact-check claim 13, api-consistency 4 | for-author | — | ✅ Fixed in 5e026a41 | |
| A8 | What asks again includes an allowed command on a path outside the project (`guides/bare-host-hook-wiring.md:219-220`) | Docs | Mostly accurate | Fact-check claim 18 (executed) | for-author | — | ✅ Fixed in 5e026a41 | |
| A9 | The bats comment says the fixture holds "the PreToolUse groups"; one of three is missing (`test/link-claude-home-wiring.bats:214`) | Tests | Mostly accurate | Fact-check claim 27 | for-author | — | ✅ Fixed in 5e026a41 | |
| A10 | Pass 2: the write is not what makes `cd sub && mv a b` ask; `cd sub && ls` asks too and `cd ./sub && ls` runs (research doc `:38`, relied on at `:44`) | Docs | Incorrect (doc-only) | Fact-check claim 10b (executed; r1 only) | for-author | — | ✅ Fixed in ba461461 | Re-fire of A2. The deeper cause: the text inferred a rule from a sample. It now gives recorded commands and claims no rule |
| A11 | Pass 2: 15 recorded calls were skipped; `ls /tmp` is not one of the 16 (research doc `:27`, `:38`) | Docs | Mostly accurate | Fact-check claims 9, 10a | for-author | — | ✅ Fixed in ba461461 | |
| A12 | Pass 2: pre-mortem rows 3 and 8: a `$HOME/...` entry gives the error line, not continued approval; a leftover copy without `shfmt` writes to stderr (research doc `:62`, `:67`) | Docs | Mostly accurate | Fact-check claims 13a, 13b | for-author | — | ✅ Fixed in ba461461 | |
| A13 | Pass 2: the unit is 192 changed lines beside the deleted files, not about 170 (research doc `:89`); 5e026a41's message says 2,010 where the count is 2,024 | Docs | Mostly accurate | Fact-check claims 14, 35 | for-author | — | ✅ Fixed in ba461461 | The commit message cannot be edited; the later commits carry the right count |
| A14 | Pass 3: `cd sub && ls` asks only where a `Read(...)` deny rule is also in force, as this repo's wiring has (research doc `:38`) | Docs | Mostly accurate | Fact-check claim 7b (executed, r1 and r2) | for-author | — | ✅ Fixed in the pass 3 fix commit | Second re-fire of A2, in the examples A10's fix had added. The example is dropped, not qualified |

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
| C11 | Pass 2: the after-release check fails on a hook with no `command` (research doc `:105`) | api-consistency 1, tech-debt T2, fact-check escalation | Minor | for-author | — | Fixed |
| C12 | Pass 2: the retirement test fails falsely when the temp path contains `auto-approve` (`test/link-claude-home-wiring.bats:233`) | security 1 (executed) | Informational | for-author | — | Fixed |
| C13 | Pass 2: the leftover #39344 comments were assigned to a build that does not plan them (research doc `:118`) | tech-debt T1 | Low | for-orchestrator-synthesis | — | Fixed: named as an item of its own |
| C14 | Pass 2: guide §2 gives #39344's check as 2.1.347 only, the wiring comment 2.1.347 to 2.1.354 (`guides/bare-host-hook-wiring.md:94`) | api-consistency 2 | Informational | for-author | — | Won't-Fix: both true; override-log row |
| C15 | Pass 2: the merge cannot retire the last hook of an event (`hooks/lib/wiring-merge.jq:38`); the retirement test names a file that is gone | tech-debt T3, T4 | Low | for-orchestrator-synthesis | — | Won't-Fix: older than the branch, this removal is not affected; override-log row |
| C16 | Pass 3: no wiring test covers a hook group that mixes our hook with a user's (`hooks/lib/wiring-merge.jq:43`) | tech-debt V1, fact-check escalation (r1, r3) | Low | for-orchestrator-synthesis | — | Deferred: the merge program is not changed here; named under "For the dev cycle"; override-log row |
| C17 | Pass 3: a fourth roadmap idea speaks of the hook as present (`docs/roadmap.md:345-351`) | tech-debt V2 | Low | for-orchestrator-synthesis | — | Deferred: the roadmap is out of scope; named under "For the dev cycle" |

---

## ↩️ Considered Overrides

Scan: pre-filter, 176 of 1165 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `review/q086` / 2026-09-28 (L110) | An edit high in the Dockerfile invalidates later layers | 🟢 → Won't-Fix | One-off cost on a cold path | Inherited; the version side effect is recorded (C4) |
| `integrate/q077-q078-q080` and `feat/hook-refuse-redirects` rows on the hook (L140, L141, L145, L146, L164 to L166) | Findings in the hook's own code | various | — | Moot: the hook is deleted |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Merging this branch's wiring into settings main's wiring made drops the auto-approve entry, and leaves the guard, the commit gate and the credentials deny once each | ✅ Confirmed | executed: linker run with both wirings, counts 1 to 0 and 1 to 1 | security-reviewer, submitted claim 24 | for-orchestrator-synthesis |
| The guard, the commit gate, the merge program, `scripts/`, `install.sh`, `link-claude-home.sh` and `docs/constraints.md` are unchanged | ✅ Confirmed | `git diff --stat main...HEAD` on those paths: empty | security-reviewer, submitted claim 25 | for-orchestrator-synthesis |
| The deleted hook's one decision output was `allow` | ✅ Confirmed | all 1,073 lines read; line 504 is the only emitter; 11 runs | security-reviewer, submitted claim 26 | for-orchestrator-synthesis |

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
