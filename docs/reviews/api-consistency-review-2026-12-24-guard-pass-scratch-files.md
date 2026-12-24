Commit: 3dd981f9

# API Consistency Review — feat/guard-pass-scratch-files

**Scope:** `git diff main...HEAD` in /workspace/.worktrees/wt-2026-12-24-guard-pass-scratch-files
**Date:** 2026-12-24
**Based on:** the three fact-check runs in shared4.md. Their findings are not repeated here.

**Result:** nothing blocks. One Minor and one Informational finding.

### Baseline Conventions

- The hook emits JSON only for ask or deny. "No opinion" is exit 0 with no output.
- Hard paths are decided first. Errors keep the stricter answer.
- Helpers are `_snake_case`, with predicates like `_is_*`, and each group sits under a `# ── … ──` banner.
- Rationale lives in the module header, wrapped at about 100 columns. Guides give a short version and point to the header.
- Each test file in `test/hooks/` has a header naming its topic, `decide`/`expect` helpers, a temp `HOME` and `CC_WEB_TAINT_DIR`, and pinned locale and git settings.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `_scratch_roots` | function | `_worktree_root`, `config_dir` | `hooks/guard-trusted-writes.py` | Consistent |
| `_under_worktree` | predicate | `_rel_under`, `_verified_worktree` | same | Consistent. The docstring says why it is not `_verified_worktree` |
| `_in_own_scratch` | predicate | `_is_soft_path`, `_is_hard` | same | Consistent enough: private, returns a bool, reads well at the call site |
| `CLAUDE_JOB_DIR`, `CLAUDE_CODE_TMPDIR` | environment input | `CLAUDE_CONFIG_DIR`, `CC_WEB_TAINT_DIR` | same | Claude Code's own names. No new setting was invented |
| `decide`, `expect`, `expect_all` | test helpers | `decide`, `expect` | `test/hooks/guard-subagent-deny.bats` | Consistent. Argument order differs because the input is a path, and it is documented |
| `guard-scratch-pass.bats` | test file | `guard-subagent-deny.bats` | `test/hooks/` | Consistent |

### Findings

#### 1. One header line breaks the docstring's wrapping

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:94`
**Move:** 2 (against the grain; not a naming finding)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
          (`<config dir>/jobs/<id>/`, background sessions), gets no opinion. _scratch_roots() derives both from
```
The line is 111 columns. The rest of the header stays within about 101. It looks like an edit that was not re-wrapped, in the paragraph the guides send readers to.

**Recommendation:** Re-wrap it, together with the "cannot be read" wording fix in the same paragraph.

#### 2. No test pins the refusal's new advice

**Severity:** Informational
**Location:** `test/hooks/guard-subagent-deny.bats:182-189`
**Move:** 3 (consumer contract, test drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
@test "the way round the deny names works: the read and the write as two commands" {
  [[ "$(reason)" == *"two separate commands"* ]]
```
This suite checks key phrases of the refusal and then follows its advice. The changed advice ("Keep that file in this session's scratchpad") has no phrase check, and the case still uses `/tmp/scratch`. My probe below shows the advice works today, so this is only a guard against later drift.

**Recommendation:** Optional: one phrase assertion in that case. Not worth another review round alone.

### The refusal and `guides/sandbox-tool-map.md`

They give the same instruction, and it can be followed. Both name:
- the same place (the session's scratchpad);
- the same names and folders to avoid;
- the same two reasons (a command naming such a path can be refused again; outside the scratchpad the Write can ask too);
- the same end route (Edit or Write, or leave it and report it).

I followed the advice through the guard as a subagent in a marked session:

| Step | Answer |
|---|---|
| Write `<scratchpad>/rev/msg.txt` | no opinion |
| `git commit -F <scratchpad>/rev/msg.txt` | no opinion |
| `python3 <scratchpad>/rev/check.py > <scratchpad>/rev/out.log` | no opinion |
| Write `<scratchpad>/rev/CLAUDE.md` | no opinion |
| `cat <scratchpad>/rev/CLAUDE.md > …` | deny, as the text warns |
| `cp <scratchpad>/rev/AGENTS.md …` | deny, as the text warns |

If the folder rule moves in a later release, a plainly named file still passes, because it is never a soft path.

**Fact-check findings that need care when fixed:**
- **Bare `skills`, `memories`, `commands` or `agents` folder** (run 1 claim 22, run 2 claim 16): I would leave the wording. "Can be refused" errs on the safe side, and splitting the list makes the instruction harder to follow. If it is changed, change the refusal and the map row together.
- **Header "cannot be read"** (run 1 claim 14): "cannot be checked" is the right fix. It also matches `guides/bare-host-hook-wiring.md`, which already says "cannot check".
- **README and the bare-host guide on links** (run 1 claim 1, run 2 claim 14): these need no full list. "Not passed" instead of "asks", plus the pointer to the header, covers the ask and deny cases.

### What Looks Good

- **No untouched text was made wrong.** I searched skills, workflows, guides, patterns, hooks (`wiring.json` included), scripts, global instructions, decisions, constraints, thoughts and `watching.md`.
  - `hooks/web-taint-mark.py`'s message says "most later writes to policy files … will ask for review or be refused", which still holds.
  - `wiring.json` describes only the deny and defer behaviour, which is unchanged.
  - The `watching.md` note about skill edits waiting on prompts concerns repository files, so it still holds.
- **The input and output contract is backward compatible.** There is no new output shape or decision value. A missing `transcript_path`, `CLAUDE_JOB_DIR` or `CLAUDE_CODE_TMPDIR` only narrows what passes or falls back to `/tmp`.
- **The new code follows the hook's order.** The check runs only in the soft branch, after both deny classes, and errors keep the ask.
- **The new tests follow the suite's setup.** The root-only `skip` matches the sibling cases. `guard-scratch-pass.bats` and `guard-subagent-deny.bats` pass here, 35 of 35. I did not run `guard-trusted-writes.bats`.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Header line not re-wrapped | Minor | `hooks/guard-trusted-writes.py:94` | High |
| 2 | Refusal's new advice has no phrase test | Informational | `test/hooks/guard-subagent-deny.bats:182-189` | High |

### Overall Assessment

The change is consistent with the hook's conventions. Apart from the wording points the fact-check already lists, the documents and messages that say when the guard asks agree with the code. Both findings can be fixed in place. I changed nothing in the repository, and my probe has ended.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the api-consistency-reviewer format, returned as the final message, covering whether every document and message that describes when the guard asks agrees with the code, and whether the new code and tests follow this hook's own conventions.
- Answered: yes, both parts
- Out of scope: whether the exemption is safe (security critic); `docs/reviews/`, not read as instructed
- Escalate: nothing
