Commit: 36f4deee

# Tech debt triage (advisory, pass 3, final confirming pass): retire-self-improvement removal

Scope: `git diff d077d614...HEAD` on `chore/retire-self-improvement` (79 files, +4817 / -11015; commits 9c392ac1, 053c9a62, a3740e8f, 30aa4603, dd782693, 36f4deee). The question is what debt the removal leaves behind or creates. This pass gives a verdict on the tree at 36f4deee. Pass 1 (`docs/reviews/tech-debt-triage-review-2026-12-06-retire-si-removal.md`) and pass 2 (`...-final.md`) are context only.

Method: read the pass-2 triage and fix commit 36f4deee in full. Re-checked every pass-2 item at HEAD. Read the whole enclosing unit `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:560-603`, docstring through `return out`), the `closure` block of `scripts/hermeticity/adapters/bash.json` (lines 23-31), and `scripts/hermeticity/adapters/README.md:45-73`. Ran `git grep` for `strict-mcp`, `lite-review` (in the roadmap, questions and watching files), `classify_skill_path` and `skill-usage-report`. Read the enforcement regex in `hooks/live-verify-gate.sh:116` to see what a comment fix there would need. The Stage-1 fact-check for this pass (`docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-p3.md`, k=3) is cited, not re-reported. Health check not re-run (the orchestrator ran it at 36f4deee: exit 0).

**Overall:** 36f4deee fixed what it targeted: the branch's own `search_dirs` sentences are now correct, `cross-project-setup.md:45` no longer lists the untracked log, the `.shellcheckrc` examples are widened, and `CLAUDE.md:10` now says out loud that `lite-review.py` lacks `--strict-mcp-config`. One item is only half fixed. The new correct sentences sit in the same files as older sentences that still say "fallback", so the README and `bash.json` each contradict themselves (Stage-1 Claim 1). Everything left is inert or deliberately carried for the two ports. **Nothing reaches Fix now, and nothing here should block the merge.**

---

## Status of pass-2 items at HEAD

**Legibility-target:** for-orchestrator-synthesis

| Pass-2 item | Status at 36f4deee |
|---|---|
| 1. Adapter comments call `search_dirs` "only the fallback" | **Partly fixed.** The branch's sentences (`README.md:69-73`, the `_search_dirs_comment` in `bash.json:29`) now say the lookup is additive. The older sentences in the same files (`README.md:50-53`, the closure `_comment` at `bash.json:24`) and the lint's own docstring (`hermeticity-lint:569-571`) still say "fallback". See item A below. |
| 2. `CLAUDE.md:10` names `lite-review.py` as a caller that breaks the rule; follow-up untracked | **Partly addressed.** The rule now discloses the gap inline ("`scripts/lite-review.py` does not pass it yet"), so a reader copying the example is warned. There is still no roadmap, questions or watching entry: `git grep -i lite-review` over `docs/roadmap.md`, `docs/working/questions.md` and `docs/working/watching.md` returns nothing. The commit body says "stays a follow-up for the cycle". See item B. |
| 3. `skill-usage-report.sh` and `classify_skill_path` have no caller | Unchanged, deliberately. The decision is assigned to the subtraction-pass brief (research doc :166-170). |
| 4. Subtraction checklist describes the retired process | Unchanged, deliberately (port). |
| 5. DD round-claim subsection with no producer | Unchanged, deliberately (outcome-check port). |
| 6. Residual prose | `cross-project-setup.md:45` **fixed**; `.shellcheckrc` scope **fixed**. `board.bats:230`, `Dockerfile:3`, `skill-recovery.md:83` unchanged (inert). One new stale line found by Stage 1 (Claim 4, spike doc :29). See item C. |

---

## Tech Debt Triage A: `search_dirs` described two ways in the same files

**Location:** `scripts/hermeticity/adapters/README.md:50-53` vs `:69-73`; `scripts/hermeticity/adapters/bash.json:24` (closure `_comment`) vs `:29` (`_search_dirs_comment`); `scripts/hermeticity-lint:569-571` (docstring of `_resolve_basename_in_dirs`)
**Nature:** documentation of gate logic, internally contradictory
**Cost of Deferral:** `+0 — inert` until someone edits `search_dirs`
**Failure Cost:** Low × Low: a maintainer who reads only the older sentence could drop a dir thinking it serves only variable-built paths, which would shrink suite closures. The newer sentence right below now gives the right model and says each dir "widens every suite's closure", and `scripts/confine-tests.sh` is the ground truth, not the lint (record 017). Downgraded from pass 2's Low × Med because the correct statement is now present in both files.
**Legibility-target:** for-author

**Evidence:**
- `scripts/hermeticity/adapters/README.md:51-52`: `  actually do: `load helpers` in `test/skills/foo.bats` means `test/skills/helpers.bash`), then falls back to` / `  the token's basename in `search_dirs` — the fallback exists because a source path is usually built from a`
- `scripts/hermeticity/adapters/README.md:69-70`: `the way the runtime does, relative to the referring file. The adapter's `search_dirs` list is searched as` / `well, by basename, for every reference (literal ones included), and its matches are added to the closure; it`
- `scripts/hermeticity/adapters/bash.json:24` (inside the closure `_comment`): `with search_dirs as the fallback for variable-built paths.`
- `scripts/hermeticity/adapters/bash.json:29` (inside `_search_dirs_comment`): `The lookup is additive, not a fallback: every reference's basename is searched in every dir listed here (literal references included)`
- `scripts/hermeticity-lint:569-571`: `    2. BASENAME IN `search_dirs`, as the fallback for a path built from a variable` / `       (`source "$BATS_TEST_DIRNAME/../scripts/foo.sh"`), which cannot be resolved` / `       literally.`
- `scripts/hermeticity-lint:595-602` (the code, which runs step 2 for every token and appends): `        # (2) basename, in the search dirs` / `        base = os.path.basename(tok)` / `        if not base:` / `            continue` / `        for d in cfg.get("search_dirs", []):` / `            for ext in exts:` / `                cand = root / d / (base + ext)` / `                if cand.is_file():` (remainder: `out.append(cand.resolve())`, then `return out` at :603)

### Carrying Cost: Low
The code is unchanged and correct; only prose disagrees. The older sentences predate the branch (Stage-1 Claim 1 notes they are outside the diff), but the branch's new sentences now sit beside them, so a reader sees both models in one file. The README's older sentence is the one under the `resolve:` heading, which is where a maintainer looks first.

### Fix Cost
- **Scope:** localized (three comment strings; one is a Python docstring)
- **Effort:** under an hour
- **Risk:** low. Comment-only. None of the three files matches the enforcement regex at `hooks/live-verify-gate.sh:116` (`^devcontainer-config/(...)`), so no `Live-verified:` trailer is needed. `bash.json` must stay valid JSON.
- **Incremental?** yes

### Urgency Triggers
- The next edit to `search_dirs`. Otherwise none.

### Recommendation

**Recommendation:** Fix opportunistically

The branch's iteration budget is spent (this is pass 3 of 3), and the lines are pre-existing, so this need not hold the merge. It is a one-word change in three places ("fallback" to "also searched, additively"); the cheapest moment is a follow-up commit right after landing, or the next touch of the lint.

---

## Tech Debt Triage B: `lite-review.py` flag gap disclosed in the rule but not on the roadmap

**Location:** `CLAUDE.md:10`; `scripts/lite-review.py` (`run_claude`); `docs/working/research-2026-12-06-retire-self-improvement-removal.md:171-173`
**Nature:** policy/implementation drift, follow-up recorded only in prose
**Cost of Deferral:** `+0 — inert` while lite review stays deferred
**Failure Cost:** Low × Low (unchanged from pass 2: a no-tools, fixed-prompt review read, not a gate)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `CLAUDE.md:10`: `` `--tools` does not remove account MCP connectors, `--strict-mcp-config` does (`scripts/lite-review.py` does not pass it yet); ``
- `docs/working/research-2026-12-06-retire-self-improvement-removal.md:171-173`: `- `scripts/lite-review.py`, which `CLAUDE.md` names as a headless caller, lacks` / `  `--strict-mcp-config` (pre-existing, outside this unit; adding it needs a live check that` / `  subscription auth still works). A possible roadmap Idea.`
- `git grep -n -i 'lite-review' -- docs/roadmap.md docs/working/questions.md docs/working/watching.md` returns no lines.

### Carrying Cost: Low
The copy-the-example risk pass 2 named is now closed by the inline disclosure. What is left is that the only trigger to fix it is a reader noticing the parenthesis. A rule that says "not yet" with no linked work item tends to stay "not yet".

### Fix Cost
- **Scope:** localized (one argv list plus a live subscription-auth check)
- **Effort:** hours, mostly the live check
- **Risk:** low to medium (a new flag needs the same live check `--bare` taught the repo to do)
- **Incremental?** yes; filing the roadmap Idea is minutes and separate

### Urgency Triggers
- Lite review being re-evaluated (deferred), or a third headless caller being added.

### Recommendation

**Recommendation:** Defer and monitor

Do not change the flags on this branch. File the roadmap Idea the research doc proposes in the landing record, so the "not yet" in `CLAUDE.md` has a work item behind it.

---

## Tech Debt Triage C: residual prose (bundle, updated)

**Nature:** documentation drift
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-author

**Evidence** (each line verbatim at HEAD):
- `docs/spikes/invocation-logger-hook-point.md:29`: `` `scripts/lib/si-morning-summary.sh` consumes both as METRIC rows for script-evaluator precondition gating (decision 012). `` The file is deleted; Stage-1 Claim 4. Inside a dated status note of a spike record, so it reads as history.
- `scripts/hermeticity/adapters/README.md:68`: ``(`test/skills/` was: 20 suites `load` from it, and the generator inside it holds two live `claude -p`.)`` One call site now (Stage-1 Claim 3).
- `test/hermeticity-lint.bats:897`: ``  # Not a bare `! grep` (FP-023): fail explicitly if the suite's own line spawns.`` Should cite FP-168 (Stage-1 Claim 2, single-replicate). Comment only; the check is correct.
- `test/scripts/board.bats:230`: ``    run grep -nE -e '^[^#]*(^|[;&|( ])(claude|curl|wget|gh)( |$)' -e 'claude_headless_flags' -- "$BOARD" ...`` Dead alternative; harmless.
- `devcontainer-config/Dockerfile:3`: `#   - decision 015: added bats, ripgrep, shellcheck (this repo's test suite and SI loop)` Stale; ride the next Dockerfile change (it is an enforcement file, so a standalone edit would cost a trailer).
- `guides/skill-recovery.md:83`: ``3. Log the failure for later investigation. If the project uses `docs/working/hypothesis-log.md`, add an entry...`` Conditional; a no-op here.

### Carrying Cost: Low
All comment or guide text; none can change behaviour.

### Fix Cost
- **Scope:** localized, about 6 one-line edits
- **Effort:** under an hour
- **Risk:** low (the Dockerfile line needs a trailer, so leave it for a real Dockerfile change)
- **Incremental?** yes

### Urgency Triggers
- none identified

### Recommendation

**Recommendation:** Carry intentionally

Each line is inert and none was written by this branch except the README sentence it re-wrapped. Batch them with item A if that follow-up commit happens; otherwise let them ride later edits to those files.

---

## Triage Summary

**Legibility-target:** for-orchestrator-synthesis

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| A | `search_dirs` called "fallback" in older lines (`README.md:50-53`, `bash.json:24`, `hermeticity-lint:569`) beside the branch's correct "additive" lines | Low | +0 until `search_dirs` is next edited | Low × Low | Under an hour | Next `search_dirs` edit | Fix opportunistically |
| B | `lite-review.py` lacks `--strict-mcp-config`; disclosed in `CLAUDE.md:10`, no roadmap entry | Low | +0 (lite review deferred) | Low × Low | Hours (live check) | Lite-review re-eval or a third caller | Defer and monitor |
| C | Residual prose: spike doc :29, README :68, `hermeticity-lint.bats:897`, `board.bats:230`, `Dockerfile:3`, `skill-recovery.md:83` | Low | +0 (inert) | | Under an hour | None | Carry intentionally |
| 3 | `skill-usage-report.sh` and `classify_skill_path` have no caller (pass-2 item 3) | Low | +0 (inert) | | Hours | Subtraction-pass brief | Defer and monitor |
| 4 | Subtraction checklist describes the retired process (pass-2 item 4) | Medium | +0 (inert until run) | | Hours to a day | Scheduled port | Carry intentionally |
| 5 | DD round-claim subsection with no producer (pass-2 item 5) | Low | +0 (inert) | | Hours | Outcome-check brief | Carry intentionally |

Fixed since pass 2 and dropped from the table: the branch's own `search_dirs` sentences, `cross-project-setup.md:45`, the `.shellcheckrc` scope, and the copy-the-example risk in `CLAUDE.md:10`.

### Recommended Order
1. Merge; nothing here blocks it.
2. In the landing record: file the roadmap Idea for `lite-review.py`'s missing `--strict-mcp-config` (B).
3. One small follow-up commit, any time: the three "fallback" lines (A), plus README :68, the spike doc :29 and the FP-168 citation from C.
4. At the subtraction-pass brief: items 3 and 4. At the outcome-check brief: item 5.

No item meets Fix now: no failure cost is above Low × Low, and no urgency trigger is imminent.

## Goal-Alignment Note
- Success criterion (restated verbatim): A tech-debt triage saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/tech-debt-triage-review-2026-12-06-retire-si-removal-p3.md, structured per the tech-debt-triage skill, first line `Commit: 36f4deee`.
- Answered: yes
- Out of scope: the two ports' design, `docs/dev-cycle.md`, roadmap content, questions files, decision records 005-020, `docs/constraints.md`; history hits under `runs/`, `archive/` and `docs/reviews/` (kept history, not debt).
- Escalate: nothing
