Commit: f5788ccc
Loop-pass short-circuit: used at 20ce8c04
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** research/mod-gap-design, full branch | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 (20ce8c04) stopped after the fact-check on one behavioural red. Pass 2 (f5788ccc) ran three fact-check replicates and four critics: security, performance, API consistency and tech debt. Each merged finding below was fixed in 4182747b. The confirming pass reviews the result.

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The check sketch reports "refused both planted mods" (exit 0) when the session stalls or dies after its liveness hook and before the mods load; its header promises exit 3 | Correctness | Incorrect (high) | Fact-check claim 21b, executed | `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:8,30-34` | for-author | — | ✅ Fixed in 32b16c8d: "refused" also needs the session's result object; four stall and crash cases added |
| R2 | The check still reads a missing marker as "refused": if the mods load but their write call fails, launch mode exits 0 | Correctness, security | Incorrect (high) | Fact-check 19 (3 of 3), Security 1, Tech debt 1; executed | `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:37-42` | for-author | — | ✅ Fixed in 4182747b: "refused" needs Claude Code's own "left out" log line for every mod; renamed-call and renamed-line cases added |

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The 564 verdicts ran under the both-ids file, not the long-id file the doc picks | Accuracy | Mostly accurate | Fact-check 3 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A2 | The launcher's second probe runs only when the first fails | Accuracy | Mostly accurate | Fact-check 8 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A3 | "About 1.3 seconds" rested on one run | Accuracy | Mostly accurate | Fact-check 18 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A4 | The list of files the Q-487 branch changes was partial | Accuracy | Mostly accurate | Fact-check 25 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A5 | "Hooks run in every phase with the option" left out the `--safe-mode` phase | Accuracy | Mostly accurate | Fact-check 26 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A6 | The re-run steps did not say where the tracer binary goes or that the order matters | Accuracy | Mostly accurate | Fact-check 28 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A7 | The tracer's header claims every path call; it redirects open, stat, access and readlink calls | Accuracy | Mostly accurate | Fact-check 29 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A8 | A label in `mod-check-cases.sh` named a "hangs up" case that did not run | Accuracy | Mostly accurate | Fact-check 30 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A9 | The design did not answer the last probe doc's warning that older releases may ignore the long id | Design | Unrouted-Escalation | Fact-check 4 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A10 | The doc says the root-owned question is unobserved, but the owner has run the Q-474 host paste (the host check of the managed file) | Accuracy | Incorrect (medium) | Fact-check 34 | for-author | — | ✅ Fixed in 4182747b | — |
| A11 | "Would have shipped inert" ignores the check planned with the short-id file | Accuracy | Mostly accurate | Fact-check 3 | for-author | — | ✅ Fixed in 4182747b | — |
| A12 | Hooks called the user's were in a `--settings` file; the user's and project's own settings files were not probed | Accuracy | Mostly accurate | Fact-check 7, 11, 14 | for-author | — | ✅ Fixed in 4182747b | — |
| A13 | The `--managed-settings` flag is itself a managed source, and the `env` block was tried with an empty directory only | Accuracy | Mostly accurate | Fact-check 8 | for-author | — | ✅ Fixed in 4182747b | — |
| A14 | Only one of three quoted timings is stored | Accuracy | Mostly accurate | Fact-check 13 | for-author | — | ✅ Fixed in 4182747b | — |
| A15 | "No matches found" should be "no relevant matches" | Accuracy | Mostly accurate | Fact-check 15 | for-author | — | ✅ Fixed in 4182747b | — |
| A16 | The mods load tens of milliseconds after the hook, not a second | Accuracy | Mostly accurate | Fact-check 21 | for-author | — | ✅ Fixed in 4182747b | — |
| A17 | A stalled check costs over a minute per probe, up to 6.5 minutes in all, with nothing on screen | Performance | Medium | Performance 2, Fact-check 27 | for-author | — | ✅ Fixed in 4182747b | — |
| A18 | The launch check also uses the real path | Accuracy | Mostly accurate | Fact-check 32 | for-author | — | ✅ Fixed in 4182747b | — |
| A19 | No re-run steps for the deny results or the 564 verdicts; script headers copied from another script | Accuracy | Mostly accurate | Fact-check 35-37 | for-author | — | ✅ Fixed in 4182747b | — |
| A20 | The plan does not say whether the new check belongs in `GATE_CODE`, as constraint H1 (a gate runs from a copy no session can edit) may ask | Security | Medium | Security 2, API 5, Tech debt 5, Fact-check escalation | for-author | — | ✅ Fixed in 4182747b | — |
| A21 | A mod refusal inside `probe_boundary` re-runs the firewall script, which cannot help and can interrupt another session | Performance | Medium | Performance 1 | for-author | — | ✅ Fixed in 4182747b | — |
| A22 | A mistyped flag silently runs the other mode and can exit 0 | API | Inconsistent | API 1 | for-author | — | ✅ Fixed in 4182747b | — |
| A23 | Exit 1 means "a mod loaded" but the launcher will also see 1 for ordinary errors | API | Inconsistent | API 2 | for-author | — | ✅ Fixed in 4182747b | — |
| A24 | Unit 2 leaves out the pass line, the guides' lists of seven checks and the stub's permissive default arm | API | Inconsistent | API 3, Tech debt 3 | for-author | — | ✅ Fixed in 4182747b | — |

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The first draft and the LD_PRELOAD attempt are not stored, so those two history notes cannot be checked | Fact-check 31 | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix: history notes, no result rests on them |
| C2 | The check planted mods on two of five load paths | Security 3 | Low | for-author | — | ✅ Fixed in 4182747b: four paths |
| C3 | Feature flags were off in every probe | Security 4 | Low | for-author | — | ✅ Fixed in 4182747b: listed as not tried |
| C4 | The refusal named two remedies without saying where they go; the install line's cache-buster was a one-off | API 4, Tech debt 2 | Minor | for-author | — | ✅ Fixed in 4182747b |
| C5 | The earlier probe doc still advises the short id | Tech debt 4 | Advisory | for-author | — | Deferred to the dev cycle's record step, named in the doc: the floor refuses edits to another unit's doc |
| C6 | The mod-probe harness is copied from run to run | Tech debt 6 | Advisory | for-author | — | Deferred: tied to the roadmap idea of a scripted version re-probe |
| C7 | The control rests on a vendor plugin id | Tech debt 7 | Advisory | for-author | — | Acknowledged: the check is behavioural for this reason |
| C8 | The launch-time estimate is unmeasured through `devcontainer exec`; both build steps re-run per project | Performance 4, 5 | Informational | for-orchestrator-synthesis | — | Acknowledged: the script prints its elapsed time |
| C9 | Whether a failed step stops the build, and the layer cache, need a real image build | Fact-check 24 | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: standard Docker behaviour |

## ↩️ Considered Overrides

No prior overrides matched this diff.

## ✅ Confirmed Good

Left to the confirming pass.

## ⚠️ Unverified Findings

All findings' evidence resolved.

## ⏭️ Skipped Core Critics

None in pass 2. Pass 1 skipped security, performance and API consistency (short-circuit on its behavioural red).

## 🧩 Composition check

R2 joined three sources and A20 four; each was fixed once, as one finding.
