Commit: 053c9a62

# Tech debt triage (advisory): retire-self-improvement removal

Scope: `git diff d077d614...HEAD` on `chore/retire-self-improvement` (commits 9c392ac1, 053c9a62). The question is what debt the removal leaves behind or creates. Out of scope per the brief: the two ports, `docs/dev-cycle.md`, the roadmap, questions files, `.gitignore` lines, decision records 005-020 themselves, `docs/constraints.md`.

Method: read the diff of every modified file. Ran a `git grep` over live (non-history) paths for the loop's names and concepts (`self-improvement`, `si-*`, `morning summary`, `hypothesis-log`, round claim, `claude_headless_flags`, `flag-removal`, `archive-working-docs`, `json-utils`, `q125`, `SI loop`). Traced callers of `scripts/skill-usage-report.sh` at d077d614 and at HEAD. Checked what the deleted tests used to enforce. Stage-1 fact-check findings (`docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal.md`) are not repeated here unless they bear on debt.

Overall: the removal is clean. The deletion stat lists only intended paths, and no live code calls a deleted file. What is left is mostly inert prose. Two items carry real (Medium) cost: the divergent-design round claim, which is half-retired, and the subtraction checklist, which is kept but describes a process that no longer exists. That second one is already on the roadmap as a port. Nothing reaches Fix now.

---

## Tech Debt Triage: DD round claim is half-retired (producer text with no context and no consumer)

**Location:** `workflows/divergent-design.md:344`, `:346`, `:419`, `:445`, `:459`; `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md` (pillar 1b)
**Nature:** structural / dead concept in an instruction file
**Cost of Deferral:** `+1 misrouted or padded DD record per non-interactive DD run that reads "multi-round" as applying to it`. With the loop gone this is low-frequency, and it is not compounding.
**Failure Cost:**
**Legibility-target:** for-author

**Evidence:**
- `workflows/divergent-design.md:344`: `- **The machine copy: the round claim.** When the multi-round trigger applies, also emit the `## Hypothesis: this round's claim` section (step 5). It records the claim in decision 012's grammar for a future round-claim evaluator.`
- `workflows/divergent-design.md:346`: `The live prompt is reserved for Path B. The trigger that selects Path C over Path B is the same multi-round context that gates the step-5 `## Hypothesis: this round's claim` section.`
- `workflows/divergent-design.md:445`: `- **Round claim** *(optional — only when DD is invoked within a multi-round generation/picker context, such as the retired self-improvement loop, where each round emitted a decision that downstream rounds had to evaluate)*`

### Carrying Cost: Medium
The only multi-round context ever named was the self-improvement loop, and the branch retires it. DD still tells the agent to emit the section and keeps an acceptance-checklist row for it (`:459`). No producer context and no consumer remain: line 344 itself says no script reads the section. Line 346 is worse than dead. It still makes "multi-round context" the trigger that selects Path C, which contradicts Path C's own definition ("no human present (a build loop / any non-interactive overnight run)"), as the Stage-1 fact-check found. Every DD invocation pays reading cost for about four paragraphs that cannot apply. Because one live rule (Path C selection) rests on the dead trigger, the debt is Medium, not Low.

### Fix Cost
- **Scope:** localized (one workflow file; the DD eval fixtures under `test/skills/divergent-design/output/` mention it only in recorded transcripts)
- **Effort:** hours
- **Risk:** low. The DD router/eval suites may assert on Path C wording, so run `test/skills/divergent-design-*.bats` and `divergent-design-router.bats` after the edit.
- **Incremental?** yes. Fixing line 346 (the Path C trigger becomes "no human present") is independent of deleting the round-claim subsection.

### Urgency Triggers
- The outcome-check port (roadmap "Outcome check for merged changes") could revive a consumer for decision-012-style claims. If it does, the round claim is worth rewording rather than deleting.
- Otherwise none identified.

### Recommendation

**Recommendation:** Fix opportunistically

Line 346 is a one-line fix and can ride along with this branch's review-fix round, since the branch's own edit created the contradiction. Whether to delete the round-claim subsection or keep it for the outcome-check port is a design call best made in that port's brief, not here.

---

## Tech Debt Triage: subtraction checklist kept but describes the retired process

**Location:** `guides/subtraction-checklist.md:3-10`, `:20-28`, `:140-150`; `guides/README.md:23`
**Nature:** documentation / staged retirement
**Cost of Deferral:** `+0 — inert` until someone runs it. Each by-hand run then pays to translate it.
**Failure Cost:**
**Legibility-target:** for-author

**Evidence:**
- `guides/subtraction-checklist.md:10`: `**When to run:** After merging an implementation branch (Step 5 of the self-improvement loop), before updating completed-tasks documentation.`
- `guides/subtraction-checklist.md:20`: `### 1. Hypothesis log (`docs/working/hypothesis-log.md`)`

### Carrying Cost: Medium
The new banner says to read the procedure as history and run it by hand. But step 1 reads a file that does not exist in the repo: `docs/working/hypothesis-log.md` is gitignored and absent in this checkout. Step 2 relies on health-check complexity warnings, which the roadmap item says are gone. Step 3's usage report still works. A by-hand runner has to rediscover which steps are dead. The owner already did one such pass (`docs/working/subtraction-proposals-2026-12-04.md`).

### Fix Cost
- **Scope:** localized
- **Effort:** hours to a day (the roadmap's rewrite includes a new complexity measure)
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- Already scheduled: roadmap "Subtraction pass at the deep audit" is to be briefed once this removal merges.

### Recommendation

**Recommendation:** Carry intentionally

The brief keeps this file on purpose for the port, the banner states its status, and the rewrite is already on the roadmap with a merge-gated first step. Fixing it in this branch would duplicate that port.

---

## Tech Debt Triage: `scripts/skill-usage-report.sh` has no programmatic caller

**Location:** `scripts/skill-usage-report.sh` (299 lines) plus `test/scripts/skill-usage-report.bats` (271 lines) and the smoke test at `test/scripts/utility-smoke.bats:10`
**Nature:** orphaned tool awaiting a port
**Cost of Deferral:** `+0 — inert` (its tests are fast unit tests; the hook's log format it reads is stable)
**Failure Cost:**
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- At d077d614 the only script caller was `scripts/flag-removal-candidates.sh:165`: `usage_script="${REPO_ROOT}/scripts/skill-usage-report.sh"`. That file is deleted on this branch.
- `scripts/skill-usage-report.sh:103-105` (HEAD): `# killed mid-write) aborted the whole report with no output — which a caller` / `# (then flag-removal-candidates.sh, since retired) read as "no removal` / `# candidates". Bad lines`
- Remaining live references: `guides/subtraction-checklist.md:53,60,147` (manual procedure) and `hooks/log-usage.sh:31` (a compat comment). There are no script or skill callers.

### Carrying Cost: Low
About 570 lines of script and tests now serve only a by-hand checklist step. They are cheap to keep: hermetic, fast, and with no dependents that could break. Also noted by the fact-check: `hooks/log-usage.sh:17` and `test/scripts/skill-paths.bats:4` list the users of `skill-paths.sh`, and this script (which sources it at `scripts/skill-usage-report.sh:19`) is missing from both. That makes the script easier to overlook as a dependent if `skill-paths.sh` changes.

### Fix Cost
- **Scope:** localized
- **Effort:** hours (delete) or none (keep)
- **Risk:** low. Deleting it now would remove the evidence source the subtraction-pass port names ("evidence from usage").
- **Incremental?** yes

### Urgency Triggers
- The subtraction-pass port either wires it into the deep audit or drops it. Revisit when that port's brief is written.

### Recommendation

**Recommendation:** Defer and monitor

Keep it until the subtraction-pass port is briefed, then decide wire-or-delete there. The two comment lists (`hooks/log-usage.sh:17`, `test/scripts/skill-paths.bats:4`) take a one-word fix that can ride with this branch.

---

## Tech Debt Triage: headless-flags policy moved from a tested helper to prose

**Location:** `CLAUDE.md:10`; deleted `test/claude-headless-flags.bats` (227 lines); callers `scripts/lite-review.py`, `test/skills/generate-reports.bash`
**Nature:** enforcement / testing (created by the removal)
**Cost of Deferral:** `+1 unchecked call site per new headless claude -p caller added`
**Failure Cost:** Low × Med: a new caller passing `--bare`, or missing a confinement flag, "fails silently" (CLAUDE.md's own words). The usual result is a lost or degraded headless run, not a breach. Under S1 the gates defend against honest slips, which is exactly this case.
**Legibility-target:** for-author

**Evidence:**
- `CLAUDE.md:10`: `- A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) never passes `--bare`, which drops subscription auth, and gets the least access it needs: ... A missing flag fails silently.`
- At d077d614, `claude_headless_flags` was defined at `scripts/self-improvement.sh:349` and used only inside that file (lines 754, 985, 1201, 1455), so the two surviving callers never used it.

### Carrying Cost: Low
Nothing regressed for the surviving callers: each already built its own flags, and `scripts/lite-review.py:28-31` documents the no-`--bare` rule inline. What went away is the one place a future caller could reuse a tested builder. The rule is now prose-only, enforced by review. One small leftover: `test/scripts/board.bats:231` still greps board.sh for `claude_headless_flags`, a name that no longer exists anywhere. The other patterns in the same grep (`claude`, `curl`, ...) carry the guard, so the dead alternative is harmless noise.

### Fix Cost
- **Scope:** localized (a shared helper or a lint over `claude -p` call sites)
- **Effort:** hours to a day
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- A third headless caller lands. The first-open-check build (roadmap line 48) includes "headless `claude -p` routing", so this trigger may be near.

### Recommendation

**Recommendation:** Defer and monitor

With two self-documenting callers, a shared helper would be premature. Re-evaluate when the first-open-check build adds its headless call: three callers is the point where a shared builder or a `--bare` grep in the health check pays off.

---

## Tech Debt Triage: residual prose references (one bundle)

**Location / Evidence** (each line verbatim at HEAD):
- `scripts/health-check.sh:482-484`: `# Skip .claude/ as well as .git/: the retired self-improvement loop parked` / `# nested git worktrees under .claude/worktrees/ (gitignored), and old` / `# checkouts can still hold them.` The fact-check found this rationale incorrect: `.claude/worktrees/` is Claude Code's own agent-worktree dir, which is the live reason for the skip. Debt: the comment invites a future "the loop is gone, drop the skip" cleanup that would re-break the gate.
- `guides/cross-project-setup.md:45`: `- **`docs/working/hypothesis-log.md`** and **`docs/working/hypothesis-backlog.md`** — Hypothesis tracking infrastructure for this repo's iterative development process.` This sits directly under line 44, which says the hypothesis tracking "were retired". The log is gone, but `hypothesis-backlog.md` is still tracked and still edited (decision 008), so the two lines read as contradictory.
- `guides/skill-recovery.md:83`: `3. Log the failure for later investigation. If the project uses `docs/working/hypothesis-log.md`, add an entry`. This is conditional, so it is harmless in other repos and a no-op here. Inert.
- `devcontainer-config/Dockerfile:3`: `#   - decision 015: added bats, ripgrep, shellcheck (this repo's test suite and SI loop)`. Stale comment. Inert (image file; editing it costs an image rebuild cycle, so ride a future Dockerfile change).
- `test/scripts/board.bats:231`: dead `-e 'claude_headless_flags'` alternative (see above).
- `scripts/health-check.sh:60`: `#  10. (Retired with the self-improvement loop; later checks keep their numbers.)`. An intentional numbering hole: other docs cite "check 11" and later numbers (research doc line 120). Inert and correctly documented; renumbering would cost more than it saves.

**Nature:** documentation drift
**Cost of Deferral:** `+0 — inert` for all except the health-check skip comment, which costs `+1 chance of a wrong cleanup per health-check edit`
**Legibility-target:** for-author

### Carrying Cost: Low
Each item is a comment or guide line. Only the `health-check.sh:482` rationale can lead to a behavior regression, and only if someone acts on it.

### Fix Cost
- **Scope:** localized, about 5 one-line edits
- **Effort:** under an hour
- **Risk:** low. `health-check.sh` is gate code, so a comment-only edit there still lands under the repo's enforcement-file trailer rule if `live-verify-gate.sh` covers it.
- **Incremental?** yes

### Urgency Triggers
- none identified

### Recommendation

**Recommendation:** Fix opportunistically

The `health-check.sh:482` comment and the `cross-project-setup.md:45` contradiction were introduced or touched by this branch, so they are cheapest to fix in its review-fix round. The Dockerfile and `skill-recovery.md` lines can wait for the next edit in those files. The check-10 hole should be carried as is.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| 1 | DD round claim half-retired; Path C trigger tied to dead "multi-round" context (`workflows/divergent-design.md:344,346,445,459`) | Medium | +1 misrouted DD record per non-interactive run reading it | | Hours | None (outcome-check port may revive a consumer) | Fix opportunistically |
| 2 | Subtraction checklist describes the retired process (`guides/subtraction-checklist.md:10,20`) | Medium | +0 (inert until run) | | Hours to a day | Scheduled (roadmap port) | Carry intentionally |
| 3 | `scripts/skill-usage-report.sh` has no programmatic caller; omitted from skill-paths user lists | Low | +0 (inert) | | Hours | At subtraction-port brief | Defer and monitor |
| 4 | Headless-flags policy now prose-only, no tested builder (`CLAUDE.md:10`) | Low | +1 unchecked call site per new headless caller | Low × Med: silent lost run | Hours to a day | Near: first-open-check adds a caller | Defer and monitor |
| 5 | Residual prose: health-check skip rationale wrong (`scripts/health-check.sh:482`), hypothesis-log listing (`guides/cross-project-setup.md:45`), Dockerfile:3, `board.bats:231`, `skill-recovery.md:83`; check-10 hole (intentional) | Low | +0 (inert), except :482 | | Under an hour | None | Fix opportunistically |

### Recommended Order
1. In this branch's review-fix round (all one-line, and all text this branch touched or created): `workflows/divergent-design.md:346` (Path C trigger becomes "no human present"), `scripts/health-check.sh:482-484` (the real reason is Claude Code's agent worktrees), `guides/cross-project-setup.md:45` (drop the log, keep or reword the backlog), and add `scripts/skill-usage-report.sh` to the lists at `hooks/log-usage.sh:17` and `test/scripts/skill-paths.bats:4`.
2. At the subtraction-pass port brief: rewrite the checklist (item 2) and decide wire-or-delete for `skill-usage-report.sh` (item 3).
3. At the outcome-check port brief: decide whether the DD round-claim subsection (item 1, rest) is deleted or becomes that check's input.
4. When the first-open-check build adds a headless `claude -p`: reconsider a shared flag builder or a `--bare` lint (item 4).
5. The Dockerfile comment and `board.bats:231` can ride any later edit to those files.

No item meets Fix now: none has a severe failure cost, and the only near trigger (item 4) is already sequenced behind another unit.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/tech-debt-triage-review-2026-12-06-retire-si-removal.md, structured per the tech-debt-triage skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: the two ports' design, `docs/dev-cycle.md`, roadmap, questions files, `.gitignore`, decision records 005-020, `docs/constraints.md` (not assessed); `runs/` and `docs/reviews/` history hits (kept history, not debt).
- Escalate: nothing
