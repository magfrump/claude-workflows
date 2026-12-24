Commit: 68b55621

# Tech-debt triage: main...HEAD at 68b55621 (feat/mod-check-gate-code)

**Result: nothing blocks landing.** The diff adds three small debts. None needs action in this branch. I read the code and its git history and ran no tests.

## 1. The hook's enforcement set has a second hand-kept exception

**Location:** hooks/live-verify-gate.sh:113-119 (pattern at :119); tests at test/hooks/live-verify-gate.bats:141 and :195
**Evidence:**
```
# The enforcement set: what cc-isolated.sh's enforcement_files() hashes, as repo
# paths. Keep in step with that function. Plus install.sh, which is not hashed but
# runs on the host and chooses the diff the human reviews (decision 035). Plus
# scripts/cc-mod-check.sh, which that function lists only as an installed copy under
```
**Nature:** structural. The pattern is defined as "that function, plus exceptions".
- The existing test walks `enforcement_files()` and checks that the hook gates each file it lists.
- Paths outside that function have only their own hand-written cases: `install.sh` before, and now the mod check.
- Another image script under `scripts/` whose exit status gates a build or launch would not turn any test red if it were left out.

**Cost of Deferral:** `+1 exception and +1 hand-written test per new boundary script outside devcontainer-config/` (one so far)
**Failure Cost:** blank. The trailer is a prompt, and the self-merge floor is a separate guard.
**Carrying Cost: Low.** The mod check has its own positive, neighbour, rename and comment-only cases, so this entry is well pinned.
**Fix Cost:** localized · hours · risk medium (it changes enforcement code, and the trailer scan accepts only one pattern line of a fixed form) · incremental: yes
**Urgency Triggers:** a second gating script under `scripts/`, or the mod check starting to source a helper (the pre-mortem already says a helper must join the lists).
**Recommendation: Carry intentionally.** Deriving the set now would be a mechanism for one path. The research doc pruned that option for sound reasons (candidate E).
**Confidence:** high on the facts, medium on the growth rate · **Legibility-target:** whoever next adds a script the image runs as a gate · **Act:** later, on a trigger

## 2. A dated observation is now in the setup guide

**Location:** guides/devcontainer-setup.md:212-215
**Evidence:**
```
- **Seen to pass:** on 2026-12-23, in the image built from 09bb6e06 with Claude Code
  2.1.357, the script printed "refused all four planted mods". A logged-in session there
```
**Nature:** documentation; a second copy of the closed watch Q-494, in `docs/working/watching.md`.
**Cost of Deferral:** `+0 — inert`. The date, commit and version keep it true as history.
**Carrying Cost: Low.** Nothing refreshes it, but the check runs again at every build and launch, so nobody relies on this line for current status. The logged-in half is useful, because the script cannot observe it.
**Fix Cost:** localized · minutes · risk low · incremental: yes
**Urgency Triggers:** Q-494 moving out of `docs/working/watching.md` (the pointer breaks), or a later version failing the check.
**Recommendation: Carry intentionally.** The watch's own closing step asked for this sentence.
**Confidence:** high · **Legibility-target:** a guide reader asking whether the protection was ever seen working · **Act:** later, only if the pointer breaks

## 3. Comments extended without re-wrapping

**Location:** scripts/lib/dev-cycle-read.sh:1061 (137 characters); the same habit at devcontainer-config/Dockerfile:498 and hooks/live-verify-gate.sh:16
**Evidence:**
```
# scripts/cc-mod-check.sh because the image build and every launch go on only when it passes. All reach a session only from a release, so
```
```
# and then the mod check pass, this hash is recorded as "verified live". Varies with every bless, so it must
```
**Nature:** formatting. Splicing text in kept the diff small.
**Cost of Deferral:** `+0 — inert`
**Carrying Cost: Low.** The `GATE_CODE` comment is the worst case. It gives one reason per path in a single run-on sentence, and the new reason shares a line with the closing "All reach a session…" clause.
**Fix Cost:** localized · minutes · risk low (comments only) · incremental: yes
**Urgency Triggers:** none identified.
**Recommendation: Fix opportunistically.** Re-wrap when `GATE_CODE` next changes, ideally as one line per path. Another commit now would move the reviewed tip for no change in behaviour.
**Confidence:** high · **Legibility-target:** whoever next edits `GATE_CODE` · **Act:** later

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | Second hand-kept exception in the enforcement set | Low | +1 exception per new boundary script | | Hours | None | Carry intentionally |
| 2 | Dated "Seen to pass" note | Low | +0 (inert) | | Minutes | None | Carry intentionally |
| 3 | Unwrapped comments | Low | +0 (inert) | | Minutes | None | Fix opportunistically |

**Recommended order:** 3 with the next `GATE_CODE` edit; 1 at its trigger; 2 only if the pointer breaks.

**Debt this diff reduces:** "PATHS' nine" in the dev-cycle skill is now pinned (test/scripts/build-loop-orchestrator.bats:790). It was unpinned before.

## Goal-Alignment Note

- **Success criterion restated:** a complete triage of main...HEAD in the skill's structure, returned as the final message.
- **Answered:** yes. Three items, all Low carrying cost, none to act on in this branch.
- **Out of scope:** the settled items were not re-filed (hand-copied gate-code list, four documents restating the hook, ungated Dockerfile and launcher lines, shebang-only changes, the loose step 0.1 wording, `hooks/wiring.json`). What the check does was not triaged either.
- **Escalate:** no debt item. For your landing step: when I looked, four `docs/reviews/code-fact-check-report*-2026-12-23-mod-check-gate-code.md` files in the worktree had uncommitted changes. They look like this pass's reports; I did not open or change them.
