Commit: 0c8fab13

# Tech-debt critique (advisory): guard-pass-scratch-files

**Nothing here should block the merge.** I recommend two small fixes now (items 1 and 2) and two when someone is next in these files (3 and 4). Items 5 and 6 should be left alone. I found no High carrying cost. All the debt I found fails towards asking, not towards opening.

## 1. The copied Claude Code folder rule has no automatic break signal

**Location:** `hooks/guard-trusted-writes.py:621-645`; the only pin is `test/hooks/guard-scratch-pass.bats:18-19`
**Nature:** dependency on undocumented upstream behaviour
**Severity:** Medium · **Confidence:** High on the gap, Medium on how often the rule will move · **Legibility-target:** for-orchestrator-synthesis
**Cost of Deferral:** `+1 unchecked assumption per Claude Code update`. The rule is known to have changed once, at 2.1.336. The container installs `latest`, and `docs/working/watching.md` records it going from 2.1.354 to 2.1.358 between 2026-12-21 and 2026-12-24.

**Evidence:**
```
        n = int.from_bytes(hashlib.sha256(sid.encode()).digest()[:8], "big") % 10**12
```
```
SID=f719b991-4e4d-4383-936f-f5de364d5526
NUM=408617057420
```
The test uses a recorded pair, which proves the hook still matches 2.1.358. It stays green after upstream changes the rule. The only other signal is prose in the research doc ("Asks on plain scratch paths again after a Claude Code update"). The pre-mortem's story 1 names the same cause: "a copied rule with no owner".

### Carrying Cost: Medium
A break is safe, but it brings back the problem this branch fixes: builds waiting unseen on a prompt (18 and 28 minutes in the brief). The ask text would not say that the scratch rule had stopped matching. Someone would have to connect the two.

### Fix Cost
- **Scope:** localized. **Effort:** under an hour. **Risk:** low; make it a warning, never a failure. **Incremental?** yes
- **Cheapest version:** no code. The cycle adds "check the scratch folder rule" to the existing version watch Q-492 (it already lists probes to re-run when the container's Claude Code version moves). The brief bars this branch from editing `watching.md`, so this step is the dev cycle's.
- **Automatic version:** a `warn` in `scripts/health-check.sh`. When `CLAUDE_CODE_SESSION_ID` is set, work out the folder and warn if it does not exist. I ran both halves by hand in this session: the variable is set in Bash, the formula gives `408617057420`, and `/tmp/claude-1000/s/408617057420/scratchpad` exists. It should call the hook's `_scratch_roots`, not copy the arithmetic a second time. I did not test it inside the confined runner, where `/tmp` may differ. It does not cover the job folder.

### Urgency Triggers
- The next Claude Code release that moves the folder; date unknown.
- Claude Code passing the scratchpad path to hooks. The derivation could then be deleted.

**Recommendation:** Fix now

Do the watch line at merge. The health-check warning is optional and can be a roadmap item.

## 2. The current layout is never tested at its real default place, `/tmp`

**Location:** `test/hooks/guard-scratch-pass.bats:102-109`
**Nature:** testing gap, tied to the old layout
**Severity:** Low · **Confidence:** High · **Legibility-target:** for-author
**Cost of Deferral:** `+0 — inert`

**Evidence:**
```
  unset CLAUDE_CODE_TMPDIR
  SESSION=no-such-session-bats
  expect '0 none' "/tmp/claude-$(id -u)/-proj/$SESSION/scratchpad/CLAUDE.md"
```
This is the only case without `CLAUDE_CODE_TMPDIR`, and it uses the pre-2.1.336 layout. The combination a normal session on 2.1.358 uses (`/tmp` plus `s/<N>`) has no test. The repo rule is "Test a check in its real default position" (log row 50). Both layouts share the `tmp` variable, so a live bug is unlikely. The cost comes later: whoever removes the old layout also loses the only `/tmp` test.

### Carrying Cost: Low

### Fix Cost
- **Scope:** localized. **Effort:** minutes. **Risk:** low. **Incremental?** yes
- The file already holds a second recorded pair. I checked that session `8006093c-d8f7-4dda-8997-9259ec15d91b` gives `197459234517`. Use that session in this case and expect `0 none` for `/tmp/claude-$(id -u)/s/197459234517/scratchpad/<name>`. The case only judges the path and creates nothing there.

### Urgency Triggers
- Removing the old layout.

**Recommendation:** Fix now

## 3. The exemption is restated in about six places, and the copies already disagree

**Location:** `hooks/guard-trusted-writes.py:92-105` (header) and `:319-321` (refusal text), `README.md:160`, `guides/bare-host-hook-wiring.md:203-207`, `guides/cc-isolated-usage.md:207-209`, `guides/sandbox-tool-map.md:44`
**Nature:** documentation duplication
**Severity:** Low · **Confidence:** High · **Legibility-target:** for-author
**Cost of Deferral:** `+up to 6 texts to re-align per change to the rule`. The hook has 30 commits since 2026-09-24.

**Evidence:** The stage 1 fact-check found inaccuracies in four of the six on the day they were written (claims 1, 23, 24, 28). For example, `README.md:160` leaves out the worktree exception:
```
`Edit` and `Write` in the session's own scratch folders pass)
```

### Carrying Cost: Medium
The copies have already diverged, so the skill's rule sets Medium as the floor. The practical harm is small: a wrong guide gives a wrong expectation, not a wrong decision by the guard.

### Fix Cost
- **Scope:** four text files plus one string. **Effort:** under an hour. **Risk:** low. **Incremental?** yes
- Four wording fixes are already due from the fact-check. Make them by shortening instead of adding the missing conditions: one sentence plus "conditions: the guard's header, Scratch". Two of the guides already point there. The refusal text must stay self-contained, because a subagent acts on it alone.

### Urgency Triggers
- The next change to the rule, such as a new folder layout (item 1).

**Recommendation:** Fix opportunistically

The due wording fixes are the opportunity.

## 4. The new test file: repeated helpers and a six-fold matrix

**Location:** `test/hooks/guard-scratch-pass.bats:46-71`, against `test/hooks/guard-subagent-deny.bats` (`decide`, `expect`)
**Nature:** test duplication and run cost
**Severity:** Low · **Confidence:** High on counts, Medium on time · **Legibility-target:** for-author
**Cost of Deferral:** `+6 guard runs per path added`, and `+1 copy of the payload helper per new guard suite`

**Evidence:**
```
  for tool in Write Edit MultiEdit; do
    for agent in '' a123; do
```
- **Run cost:** the file starts the guard 512 times for 24 cases, about 21 each. `guard-subagent-deny.bats` does 155 for 11. All 24 cases passed.
- **Time:** the run took 2 min 15 s on a 16-core machine at load 60 to 70, so do not read that as a normal time. An earlier run under my 110 s limit was cut off after 22 cases. The file is tagged `fast`, which `scripts/run-tests.sh:27` defines as "<1s each".
- **Why the matrix adds little:** `_in_own_scratch(fp, data)` reads neither the tool nor the agent ID. `main` sends all three tools through one branch.
- **Helpers:** `decide` and `expect` are near copies of the other suite's, differing in payload and in where output goes. `guard-trusted-writes.bats` has a third style (`file_payload`, `guard`, `assert_decision`). I found no substantial duplication of test cases: the older suite's worktree cases cover worktrees under `.claude/`, not scratch.

### Carrying Cost: Low

### Fix Cost
- **Scope:** localized. **Effort:** minutes for the matrix, about an hour for a shared helper. **Risk:** low. **Incremental?** yes
- **Matrix:** keep all six combinations for one pass case per folder and one ask case, and use `Write` from the main conversation elsewhere. That cuts most of the 512 runs. The brief's criterion 1 (all three tools, both callers, under either folder) still holds.
- **Helper:** leave the copies until a fourth guard suite appears. Merging now would edit two settled suites for little gain.

### Urgency Triggers
- The fast test run becoming a bottleneck on a loaded machine. Other suites were running alongside this one today.

**Recommendation:** Fix opportunistically

## 5. Support for the pre-2.1.336 folder layout

**Location:** `hooks/guard-trusted-writes.py:639-641`; `test/hooks/guard-scratch-pass.bats:83-86`
**Nature:** compatibility code with no stated removal condition
**Severity:** Low · **Confidence:** High on cost, Medium on whether it is still used · **Legibility-target:** for-author
**Cost of Deferral:** `+0 — inert`

**Evidence:**
```
        project = Path(str(data.get("transcript_path") or "")).parent.name
        if project and project != "..":
            roots.append((tmp, Path(user, project, sid, "scratchpad")))
```

### Carrying Cost: Low
Three lines and one test case. They are the hook's only use of `transcript_path`. The path still has to contain this session's own ID, so another session's folder does not qualify.

### Fix Cost
- **Scope:** localized. **Effort:** minutes, after item 2. **Risk:** low; an older bare-host install would get its asks back. **Incremental?** yes

### Urgency Triggers
- None imminent. The research doc says the 2.1.358 program still names both forms, which is a reason to keep it.

**Recommendation:** Carry intentionally

Add half a line to the docstring saying when it can go, for example "drop once no supported install is older than 2.1.336 and the program no longer names this form". The older `.claude/wt-*` case in this file shows how such support stays on, with explanations in several places.

## 6. Two worktree checks in one file

**Location:** `_under_worktree` (`hooks/guard-trusted-writes.py:647-659`) beside `_verified_worktree` (`:480-524`) and `_is_soft_path` (`:540-557`)
**Nature:** apparent duplication, mostly not real
**Severity:** Low · **Confidence:** High · **Legibility-target:** for-author
**Cost of Deferral:** `+0 — inert`

**Evidence:**
```
            if not stat.S_ISDIR(os.lstat(d / ".git").st_mode):
                return True
```
against
```
        if not stat.S_ISREG(st.st_mode) or st.st_size > 4096:
            return None
```
The two need opposite defaults:

| Function | A worktree means | So when in doubt |
|---|---|---|
| `_verified_worktree` | fewer asks | it must prove the worktree is real |
| `_under_worktree` | the ask stays | anything odd counts as a worktree |

Using `_verified_worktree` for scratch would be a regression: a broken or unverifiable `.git` file would lose its ask. What they really share is the pattern "inside the folder as written and resolved", a few lines each time.

### Carrying Cost: Low
The risk is a later cleanup that merges them. Neither function mentions the other.

### Fix Cost
- **Scope:** localized. **Effort:** minutes for a comment; merging is not recommended. **Risk:** medium if merged. **Incremental?** yes

### Urgency Triggers
- A third worktree rule in this file, or someone proposing a shared helper.

**Recommendation:** Carry intentionally

One docstring sentence in `_under_worktree` is enough: "Not `_verified_worktree`: there a worktree loosens the rule and must be proved; here it keeps the ask, so doubt counts as one."

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | Copied folder rule, no break signal | Medium | +1 unchecked assumption per Claude Code update | | Minutes (watch line) to an hour (warning) | Next layout change | Fix now |
| 2 | Current layout untested at `/tmp` | Low | +0 (inert) | | Minutes | None | Fix now |
| 3 | Rule restated in six places | Medium | +up to 6 texts per rule change | | Under an hour | None | Fix opportunistically |
| 4 | Test matrix and copied helpers | Low | +6 guard runs per path | | Minutes (matrix) | None | Fix opportunistically |
| 5 | Old folder layout | Low | +0 (inert) | | Minutes | None | Carry intentionally |
| 6 | Two worktree checks | Low | +0 (inert) | | Minutes (comment) | None | Carry intentionally |

Failure cost is blank throughout because none of these items lets through a write that is stopped today.

### Recommended Order
1. On this branch, in one pass: item 2, the item 3 wording fixes already due from the fact-check, the item 4 matrix cut, and the two docstring sentences (5 and 6). The docstring changes touch the enforcement file. The README says a comment-only change passes `live-verify-gate.sh` without a trailer, but I did not check whether a docstring counts as a comment.
2. At landing, by the dev cycle: the watch line for item 1.
3. Later, if wanted: the health-check warning for item 1.

**Not checked:** test time on an idle machine, and whether any session still gets the old layout on 2.1.358. I changed nothing in the repository, and my probes have stopped.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the tech-debt-triage format, returned as the final message, on the debt this diff adds or could cheaply remove, each with carry cost, fix cost and what would make it urgent.
- Answered: yes
- Out of scope: security of the exemption, and the guard's existing size and header length (884 lines, mostly older than this branch)
- Escalate: item 1's watch line, because the brief bars this branch from editing `docs/working/watching.md`; the dev cycle has to add it
