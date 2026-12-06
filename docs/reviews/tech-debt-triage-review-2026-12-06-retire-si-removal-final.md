Commit: 30aa4603

# Tech debt triage (advisory, final confirming pass): retire-self-improvement removal

Scope: `git diff d077d614...HEAD` on `chore/retire-self-improvement` (commits 9c392ac1, 053c9a62, a3740e8f, 30aa4603). The question is what debt the removal leaves behind or creates. Out of scope per the brief: the two ports, `docs/dev-cycle.md`, the roadmap, questions files, `.gitignore` lines, decision records 005-020 themselves, `docs/constraints.md`.

Method: read the pass-1 triage (`docs/reviews/tech-debt-triage-review-2026-12-06-retire-si-removal.md`) and the fix commit 30aa4603 in full. Re-checked every pass-1 item at HEAD. Read the enclosing units the fix commit touched: `_resolve_basename_in_dirs` in `scripts/hermeticity-lint` (lines 584-602), `run_claude` in `scripts/lite-review.py` (lines 165-185), and the Path C block of `workflows/divergent-design.md` (lines 340-346). Ran `git grep` for `claude_headless_flags`, `skill-usage-report`, `classify_skill_path` and `strict-mcp` over live paths. The Stage-1 fact-check summary (final pass, k=3) is used where it bears on debt.

**Overall:** the fix commit closed most of the pass-1 ride-along items: the Path C trigger at `divergent-design.md:346`, the health-check `.claude/` skip reason, and the two skill-paths caller lists. What is left is still mostly inert. The fix round created one item: the hermeticity adapter comments now describe `search_dirs` wrongly. It also confirmed one item without tracking it: `lite-review.py` breaks the reworded `CLAUDE.md` rule, and the only record of that is a line in the research doc. Nothing reaches Fix now.

---

## Status of pass-1 items at HEAD

| Pass-1 item | Status at 30aa4603 |
|---|---|
| 1. DD Path C trigger tied to "multi-round" (`divergent-design.md:346`) | **Fixed.** Now reads "no human is present to answer". The rest of the round-claim subsection stays for the outcome-check port, as pass 1 recommended. |
| 2. Subtraction checklist describes the retired process | Unchanged. Still carried on purpose for the port (banner at `guides/subtraction-checklist.md:3-6`). |
| 3. `skill-usage-report.sh` orphaned; missing from the skill-paths user lists | Lists **fixed** (`hooks/log-usage.sh:17`, `test/scripts/skill-paths.bats:3-5`). Orphan status unchanged; see the item below, which adds `classify_skill_path`. |
| 4. Headless-flags policy is now prose only | Rule reworded and widened. A known non-compliant caller is now named in it; see the item below. |
| 5. Residual prose | `health-check.sh:482-484` **fixed**. `cross-project-setup.md:45` reworded but still lists an untracked file. `Dockerfile:3`, `board.bats:230`, `skill-recovery.md:83` unchanged (inert). |

---

## Tech Debt Triage: hermeticity adapter comments misdescribe `search_dirs` (created by the fix round)

**Location:** `scripts/hermeticity/adapters/README.md:67-72`; `scripts/hermeticity/adapters/bash.json:29` (`_search_dirs_comment`)
**Nature:** documentation of gate logic, wrong mental model
**Cost of Deferral:** `+0 — inert` until someone edits `search_dirs`, and then `+1 chance of a wrong edit per edit`
**Failure Cost:** Low × Med: a reader who believes the comment could drop a dir, thinking it only serves variable-built paths. That can silently shrink a suite's closure, so a network call the lint should flag is missed. Under S1 the gates defend against honest slips, which this is. `scripts/confine-tests.sh`, not the lint, is the ground truth (record 017), so a lint miss is not a breach.
**Legibility-target:** for-author

**Evidence:**
- `scripts/hermeticity/adapters/README.md:69-70`: `the way the runtime does, relative to the referring file. The adapter's `search_dirs` list is only the fallback` / `for a path built from a variable, which cannot be resolved literally; `test/skills` joined it when the`
- `scripts/hermeticity/adapters/bash.json:29` (end of `_search_dirs_comment`): `It is a fallback, not the rule below: resolution relative to the referring file still comes first.`
- `scripts/hermeticity-lint:595-601` (the code, inside `_resolve_basename_in_dirs`): `        # (2) basename, in the search dirs` / `        base = os.path.basename(tok)` / `        if not base:` / `            continue` / `        for d in cfg.get("search_dirs", []):` / `            for ext in exts:` / `                cand = root / d / (base + ext)`

### Carrying Cost: Low
Step (2) runs for every reference token, literal ones included, and adds its matches to the step (1) result. It is not a fallback. The Stage-1 fact-check (r3) found the same thing. The comments were added by commit 30aa4603 itself, so the debt is new. It sits next to gate logic, and `search_dirs` is the knob a future maintainer will turn. The README's own lead rule ("Enumerating helper directories does not work as the primary rule") is still true. Only the "only the fallback" clause is wrong.

### Fix Cost
- **Scope:** localized (two comment strings)
- **Effort:** under an hour
- **Risk:** low. Comment-only. `bash.json` is data the lint reads, so the edit keeps the JSON valid and touches only the `_comment` key. Whether it needs an enforcement-file trailer depends on what `hooks/live-verify-gate.sh` covers.
- **Incremental?** yes

### Urgency Triggers
- The next edit to `search_dirs` (for example, a new helper dir under `test/`).
- Otherwise none identified.

### Recommendation

**Recommendation:** Fix opportunistically

This branch's own fix commit created the error, so this branch's review-fix round is the cheapest place to fix it. The fix is one sentence in each file: "searched by basename for every reference, in addition to the referring-file lookup".

---

## Tech Debt Triage: `CLAUDE.md` rule names a caller that breaks it, with no tracked follow-up

**Location:** `CLAUDE.md:10`; `scripts/lite-review.py:165-185` (`run_claude`); `docs/working/research-2026-12-06-retire-self-improvement-removal.md:169-171`
**Nature:** policy/implementation drift, untracked follow-up
**Cost of Deferral:** `+0 — inert` (lite review is deferred per the memory index), but `+1 copy of the non-compliant pattern per new headless caller modelled on lite-review.py`
**Failure Cost:** Low × Low: without `--strict-mcp-config` a no-tools call can still be offered account MCP connectors. With `--tools ""` and a fixed system prompt, misuse needs the model to reach for a connector during a review read. That is unlikely, and the run is not a gate.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `CLAUDE.md:10`: `- A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) never passes `--bare`, ... `--tools` does not remove account MCP connectors, `--strict-mcp-config` does; `--restricted --safe-mode` drop the user's settings and hooks.`
- `scripts/lite-review.py:170-175`: `                "claude", "-p",` / `                "--model", model,` / `                "--output-format", "json",` / `                "--system-prompt", SYSTEM_PROMPT,` / `                "--tools", "",` / `                "--no-session-persistence",`
- `docs/working/research-2026-12-06-retire-self-improvement-removal.md:169-171`: `- `scripts/lite-review.py`, which `CLAUDE.md` names as a headless caller, lacks` / `  `--strict-mcp-config` (pre-existing, outside this unit; adding it needs a live check that` / `  subscription auth still works). A possible roadmap Idea.`

### Carrying Cost: Low
`generate-reports.bash:228` passes the full set (`--strict-mcp-config --restricted --safe-mode`). `lite-review.py` passes none of the three. Before this branch the rule did not name these flags, so the gap is pre-existing, but the rule now cites `lite-review.py` as an example while that file does not comply. A reader copying "the example caller" copies the gap. The commit body of 30aa4603 calls it "left as a follow-up". The follow-up exists only as "A possible roadmap Idea" in the research doc. `git grep strict-mcp` finds no roadmap, questions or watching entry, so it stays in working docs and nothing tracks it.

### Fix Cost
- **Scope:** localized (one argv list, plus a live subscription check)
- **Effort:** hours (dominated by the live check the research doc asks for)
- **Risk:** low to medium. Pass 1 recorded that `--bare` silently broke subscription auth. A new flag needs the same live check before it lands.
- **Incremental?** yes. Filing the roadmap Idea is separate from making the change.

### Urgency Triggers
- Lite review being re-evaluated (it is deferred), or the first-open-check build adding a third headless caller (pass-1 item 4).

### Recommendation

**Recommendation:** Defer and monitor

Changing the flags needs a live check, which this branch should not take on. The cheap half is to file the roadmap Idea the research doc names, so the follow-up is tracked. That can ride the landing record. Revisit when lite review or a third headless caller is next touched.

---

## Tech Debt Triage: usage-report chain orphaned (`skill-usage-report.sh` plus `classify_skill_path`)

**Location:** `scripts/skill-usage-report.sh`; `scripts/lib/skill-paths.sh:86` (`classify_skill_path`); `test/scripts/skill-paths.bats:88-103`
**Nature:** orphaned code awaiting a port
**Cost of Deferral:** `+0 — inert`
**Failure Cost:**
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `git grep classify_skill_path -- ':!docs' ':!runs' ':!archive'` returns only `scripts/lib/skill-paths.sh:86:classify_skill_path() {` and the test file `test/scripts/skill-paths.bats`, with no caller.
- `docs/working/research-2026-12-06-retire-self-improvement-removal.md:166-168`: `subtraction-pass brief should decide `scripts/skill-usage-report.sh` and` / ``classify_skill_path` in `scripts/lib/skill-paths.sh`, whose only caller was the deleted` / `morning summary.`

### Carrying Cost: Low
This extends pass-1 item 3. The tests are hermetic and fast. The research doc assigns the decision to the subtraction-pass brief, but that assignment sits in a working doc. A brief writer who starts from the roadmap item alone may not see it.

### Fix Cost
- **Scope:** localized
- **Effort:** hours
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The subtraction-pass port brief (already sequenced after this merge).

### Recommendation

**Recommendation:** Defer and monitor

Decide wire-or-delete in the subtraction-pass brief. Make sure that brief links research doc lines 164-168 so both orphans are in view.

---

## Tech Debt Triage: residual prose (one bundle, updated)

**Location / Evidence** (each line verbatim at HEAD):
- `guides/cross-project-setup.md:45`: `- **`docs/working/hypothesis-log.md`** and **`docs/working/hypothesis-backlog.md`** — This repo's hypothesis records, kept as history since the loop that fed them was retired.` Only the backlog is tracked (`git ls-files` lists `docs/working/hypothesis-backlog.md` alone). The log is gitignored, so "kept as history" is not true of it. All three Stage-1 runs found this. Inert, but it misleads.
- `test/scripts/board.bats:230`: `    run grep -nE -e '^[^#]*(^|[;&|( ])(claude|curl|wget|gh)( |$)' -e 'claude_headless_flags' -- "$BOARD" ...`. The dead alternative names a function that no longer exists anywhere. Harmless, because the first pattern carries the guard.
- `devcontainer-config/Dockerfile:3`: `#   - decision 015: added bats, ripgrep, shellcheck (this repo's test suite and SI loop)`. Stale. Ride the next Dockerfile change.
- `guides/skill-recovery.md:83`: `3. Log the failure for later investigation. If the project uses `docs/working/hypothesis-log.md`, add an entry`. Conditional, and a no-op here. Inert.
- `.shellcheckrc:5-10`: the examples read as exhaustive, but 18 live scripts and two suites emit SC1091 the same way (Stage-1 r2, r3). The suppression is right; only the stated scope is narrow. Inert.
- `scripts/health-check.sh:60`: the intentional check-10 numbering hole. Carry it as is.

**Nature:** documentation drift
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-author

### Carrying Cost: Low
Every item is a comment or guide line, and none can lead to a behaviour regression now that the `health-check.sh:482` rationale is fixed.

### Fix Cost
- **Scope:** localized, about 4 one-line edits
- **Effort:** under an hour
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- none identified

### Recommendation

**Recommendation:** Fix opportunistically

`cross-project-setup.md:45` is a line this branch edited twice, so dropping `hypothesis-log.md` from it is cheapest now. The rest can wait for the next edit to those files.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| 1 | Adapter comments call `search_dirs` "only the fallback"; the code adds basename matches for every reference (`adapters/README.md:69-70`, `bash.json:29`), created by 30aa4603 | Low | +0 until `search_dirs` is next edited | Low × Med: a lint closure could shrink silently | Under an hour | Next `search_dirs` edit | Fix opportunistically |
| 2 | `CLAUDE.md:10` names `lite-review.py` as a caller; it lacks `--strict-mcp-config`/`--restricted --safe-mode`; the follow-up is untracked | Low | +1 copied gap per new caller modelled on it | Low × Low | Hours (live check) | Lite-review re-eval or a third caller | Defer and monitor |
| 3 | `skill-usage-report.sh` and `classify_skill_path` have no caller | Low | +0 (inert) | | Hours | Subtraction-pass brief | Defer and monitor |
| 4 | Subtraction checklist describes the retired process (pass-1 item 2) | Medium | +0 (inert until run) | | Hours to a day | Scheduled port | Carry intentionally |
| 5 | DD round-claim subsection with no producer context (pass-1 item 1, Path C part fixed) | Low | +0 (inert) | | Hours | Outcome-check brief | Carry intentionally |
| 6 | Residual prose: `cross-project-setup.md:45` lists the untracked log, `board.bats:230`, `Dockerfile:3`, `skill-recovery.md:83`, `.shellcheckrc` scope | Low | +0 (inert) | | Under an hour | None | Fix opportunistically |

Item 5 drops from Medium to Low because the one live rule that rested on the dead trigger (Path C selection) is fixed. What remains is an optional section gated on a context that no longer occurs.

### Recommended Order
1. In this branch's review-fix round, if one runs (all comment or guide text this branch wrote): item 1's two comments, and `cross-project-setup.md:45` (item 6).
2. In the landing record: file the roadmap Idea for `lite-review.py`'s missing flags (item 2), which the research doc proposes but nothing tracks.
3. At the subtraction-pass brief: items 3 and 4 together.
4. At the outcome-check brief: item 5.
5. The remaining prose in item 6 can ride later edits to those files.

No item meets Fix now: no failure cost is severe, and no urgency trigger is imminent.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/tech-debt-triage-review-2026-12-06-retire-si-removal-final.md, structured per the tech-debt-triage skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: the two ports' design, `docs/dev-cycle.md`, roadmap, questions files, `.gitignore`, decision records 005-020, `docs/constraints.md` (not assessed); `runs/`, `archive/` and `docs/reviews/` history hits (kept history, not debt).
- Escalate: nothing
