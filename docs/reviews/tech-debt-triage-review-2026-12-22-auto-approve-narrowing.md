Commit: 5949d959

# Tech Debt Triage: fix/auto-approve-narrowing (whole branch, advisory)

**Bottom line:** no debt item blocks the merge. One small item is worth folding into the planned post-pass fixes (D1). Two need a roadmap line so the research doc's hand-off is not lost (D2, D3). One hangs on Q-475, the open owner question on keeping, retiring or redesigning this hook (D4). One should be left alone (D5).

I read the hook, the research doc and the test diff in full. I ran one hook probe with four commands; no process is left and the worktree is untouched. Effort figures are estimates.

## Triage Summary

| # | Debt item | Carrying | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| D1 | "Approves less" list kept by hand in two places | Medium | +2 places to edit per trust-rule change | | under 1 hour | This branch's fix commit | Fix now |
| D2 | Two known over-approvals left: exact `Bash(X)` rules and `Edit` ask rules | Medium | +0, inert | Med × Med | Hours | Next change to this hook | Fix opportunistically |
| D3 | Guide says the hook does not read deny rules | Low | +0, inert | | Minutes | Merge makes it false | Fix opportunistically |
| D4 | Hook re-implements Claude Code's trust and settings lookup, checked by hand per version | Medium | +1 manual re-probe per Claude Code release checked | Low × Med | Days, or removal | Q-475; next version move | Defer and monitor |
| D5 | Writer list differs from the guard hook's | Low | +0, inert | | Hours, plus probes | None | Carry intentionally |

---

## D1: the "approves less" list is maintained twice

**Location:** `hooks/auto-approve-allowed-commands.sh:127-134`; `docs/working/research-2026-12-22-auto-approve-narrowing.md:40-46`
**Nature:** documentation duplication
**Cost of Deferral:** +2 places to edit per trust-rule change
**Legibility-target:** for-author

**Evidence**
- hook:129-130: `It approves less than Claude Code would there; in` / `# a session started in a subfolder (that folder's own files) or a worktree (the`
- doc:40: `It approves less than Claude Code would in these cases:`

### Carrying Cost: Medium
The duplication has already caused a defect. The fact-check found the same omission in both lists: a session that moved to another worktree or repository. The branch also grew the header from 111 to 147 lines (whole file 917 to 1039), so a third partial list would be hard to spot.

### Fix Cost
- **Scope:** localized, two files already in the brief's `Paths:`
- **Effort:** under 1 hour
- **Risk:** low; comments and prose only
- **Incremental?** yes

### Urgency Triggers
- Both lists are about to be edited for the fact-check findings. The planned git-gives-no-answer fix also changes what they must say.

### Recommendation
**Recommendation:** Fix now

Keep the full list in the header, which ships with the hook. Replace doc:42-46 with a pointer plus the one fact only the doc holds: the bare-repository case was "not checked against Claude Code". This is a trivial fix and needs no plan doc. Leave the rest of the header alone, since Q-475 may remove it.

---

## D2: two known over-approvals remain

**Location:** `parse_bash_rule` and `is_command_allowed` (hook:307-319, :360-378); `SETTINGS_RULES_JQ` (hook:250-270)
**Nature:** behavioural divergence from Claude Code, deliberately out of this brief's scope
**Cost of Deferral:** +0 — inert
**Failure Cost:** Med × Med — a user who wrote an exact rule or an `Edit` ask rule loses the prompt they asked for; deny rules still hold
**Legibility-target:** for-orchestrator-synthesis

**Evidence**
- hook:317: `  RULE_BODY=${RULE_BODY%:\*}` drops the only marker separating `Bash(touch)` from `Bash(touch:*)`.
- hook:267 emits a record for `.deny` only: `(select(any((.deny // [])[]; type == "string" and test("^Edit(\\(|$)"))) | "E")`
- doc:152: `On 2.1.354 Claude Code runs `touch` but prompts for `touch x` under `Bash(touch)`; the hook approves both.`
- My probe at HEAD, with allow `Bash(touch)` and `Bash(cp:*)` and both a deny and an ask on `Edit(~/.qpp/**)`: `touch x` and `cp a ~/.qpp/t` each returned `"permissionDecision":"allow"`. The second shows the ask rule is ignored. With this deny present, Claude Code itself denies the literal path.

### Carrying Cost: Medium
Both are existing behaviour, measured and documented, but they are the same class of defect this branch exists to remove. Anyone relying on "the hook approves nothing Claude Code would not" must remember two exceptions.

### Fix Cost
- **Scope:** localized, one hook and its test file
- **Effort:** hours
- **Risk:** medium. Exact matching adds prompts for users whose `Bash(X)` rules work as prefixes today, so the corpus replay must be repeated. Ask rules need a choice between silence whenever any `Edit` ask exists and matching the path; the first is far cheaper.
- **Incremental?** yes, the two are independent

### Urgency Triggers
- Q-475 answered [1] (keep) or [3] (redesign). Answer [2] (retire) removes the need.
- A shipped or project settings file gaining an `Edit(...)` ask rule.

### Recommendation
**Recommendation:** Fix opportunistically

Do not widen this branch: the brief limits it to three cases. The dev cycle should file one roadmap item for both, tied to Q-475, because they currently live only in the research doc's "For the dev cycle". I found no matching roadmap or watching entry in this checkout.

---

## D3: the wiring guide becomes false on merge

**Location:** `guides/bare-host-hook-wiring.md:202-210`
**Nature:** stale documentation
**Cost of Deferral:** +0 — inert
**Legibility-target:** for-orchestrator-synthesis

**Evidence**
- guide:210: `It emits only `allow` or nothing, and it does not read deny rules: Claude Code`
- hook:83-84: `The` / `# hook reads one deny rule, Edit, and only to approve less:`

### Carrying Cost: Low
The error is in the safe direction. The practical cost is a bare-host user wondering why project rules stopped approving: the guide's list of conditions mentions neither workspace trust nor write targets.

### Fix Cost
- **Scope:** localized, one paragraph
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The merge itself makes the sentence wrong.

### Recommendation
**Recommendation:** Fix opportunistically

The guide is outside the brief's `Paths:`, and the brief says to name the wrong line, which doc:156 does. The dev cycle should correct it with or right after the merge.

---

## D4: a second implementation of Claude Code's trust and settings lookup

**Location:** `workspace_trusted` and `settings_files` (hook:177-234); probes in `runs/auto-approve-narrowing-2026-12-22/`
**Nature:** structural; coupling to another program's undocumented behaviour
**Cost of Deferral:** +1 manual re-probe per Claude Code release checked
**Failure Cost:** Low × Med — a release that tightens trust or moves the record could leave the hook approving from a stale one; an unknown record shape reads as untrusted, so most drift costs prompts instead
**Legibility-target:** for-orchestrator-synthesis

**Evidence**
- hook:178-179: `local record="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/.config.json"` / `[[ -e "$record" ]] || record="${CLAUDE_CONFIG_DIR:-$HOME}/.claude.json"`
- hook:121: `# the user trusts the workspace, and so does the hook (measured on 2.1.354:`
- `docs/roadmap.md:129`: `the same probes have now needed a build loop three times in a week (2.1.347, 2.1.348, 2.1.354)`
- `live-check.sh.txt`: `r harness/run-probe.sh p4a-realhook harness/p4a-realhook.json harness/p4a-cmds.json`. No tracked file has `p4a-` in its path, and the replay's `calls.jsonl` is not tracked either.

### Carrying Cost: Medium
The branch swaps an over-approval for a copy of internal lookup rules: record location, key derivation, worktrees and subfolders. That is right for the brief, but it adds facts that each release can invalidate. The recorded probes are good evidence, yet they cannot be re-run from the repo as they stand; the harness has to be reassembled first.

### Fix Cost
- **Scope:** cross-cutting: a re-probe script with stored expected verdicts, or retiring the hook
- **Effort:** days for the script; retiring is smaller but brings back prompts on 13 of the 168 corpus calls (Q-475's figure, from 2.1.347)
- **Risk:** medium; a wrong expected-verdict file would hide drift
- **Incremental?** yes

### Urgency Triggers
- Q-475 being answered.
- The container moving past 2.1.354; it installs `latest`.

### Recommendation
**Recommendation:** Defer and monitor

Revisit when Q-475 is answered or the version moves, whichever is first. The script idea is already at roadmap:129. Two additions are worth making there: include the trust matrix, and commit its input files. This branch is also new input for Q-475, whose text still says "917-line hook" and "two over-approvals". It is now 1039 lines, with three over-approvals narrowed and two more known.

---

## D5: the writer list differs from the guard hook's

**Location:** `writer` in `SHAPE_FILTER` (hook:733-736); `WRITE_PRIMITIVE` in `hooks/guard-trusted-writes.py:464-472`
**Nature:** parallel lists in two languages
**Cost of Deferral:** +0 — inert
**Legibility-target:** for-author

**Evidence**
- hook:735: `| ($n | IN("cp","mv","install","ln","tee"))`
- guard:469-470: `r"|\bdd\b[^\n]*\bof=|\btruncate\b"             # dd of=, truncate` / `r"|\b(cp|mv|install|rsync)\b"                  # copy/move/install (dest ambiguous)`
- My probe: with `Bash(rsync:*)` allowed and `Edit(~/.qpp/**)` denied, `rsync a ${HOME}/.qpp/t` returned `allow`; the same command with `cp` returned nothing.

### Carrying Cost: Low
The lists answer different questions. The guard looks for possible writes to policy files; this hook copies the commands for which prompts were measured. The gap is declared at hook:91-92 (`RESIDUALS: other writers`).

### Fix Cost
- **Scope:** localized if names are only added; cross-cutting if the lists are shared
- **Effort:** hours, mostly probing
- **Risk:** medium. What Claude Code does natively for `rsync` or `dd` here was not measured, so adding them could create prompts it would not raise, which the brief calls a defect.
- **Incremental?** yes

### Urgency Triggers
- A probe showing that Claude Code prompts for another writer under an `Edit` deny.

### Recommendation
**Recommendation:** Carry intentionally

Do not unify the lists. Add a name here only when a probe shows Claude Code prompts for it.

---

### Recommended Order
1. D1, in the fix commit already planned for the fact-check findings.
2. D3, by the dev cycle with or right after the merge.
3. D2, filed as one roadmap item conditional on Q-475.
4. D4, revisited at Q-475 or the next version move.
5. D5, no action.

## Goal-Alignment Note
- **Success criterion:** "A markdown tech-debt triage structured per the tech-debt-triage skill, every item with location, verbatim evidence, cost to carry, cost to fix and a recommendation."
- **Answered:** yes
- **Out of scope:** fixing the fact-check findings (already planned); the hook's older extractor code; security and correctness verdicts.
- **Escalate:** D2 and D3 need dev-cycle filing. Q-475's text understates the hook's size and its known over-approvals; that file belongs to the dev cycle.
- **Decisions I made:** left out the test gaps in the fact-check summary, since they are already being fixed; rated D2 from its recorded measurements plus my hook-only probe, with no `claude` run.
