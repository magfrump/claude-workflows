Commit: 0c8fab13

# API Consistency Review — feat/guard-pass-scratch-files

**Scope:** `git diff main...HEAD` in /workspace/.worktrees/wt-2026-12-24-guard-pass-scratch-files: the guard, its messages and guides, and its hook input, environment and test conventions
**Date:** 2026-12-24
**Based on:** the stage 1 fact-check findings in shared2.md

## Baseline Conventions

- **Where the ask rule is written.** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:226` names five texts that repeat it: the guard's header, the subagent refusal, `guides/sandbox-tool-map.md`, `guides/bare-host-hook-wiring.md` and `guides/cc-isolated-usage.md`. This branch edited all five, plus the README line.
- **Refusal text.** `SUBAGENT_BASH` must be "enough to go on from, since the agent acts on it alone" (`hooks/guard-trusted-writes.py:305-306`).
- **Output.** JSON only for ask or deny. "No opinion" is exit 0 with no output.
- **Code.** Private `_snake_case` helpers under a `# ── … ──` section line. Checks that relax a rule return the strict answer on any error.
- **Tests.**
  - Files: one bats file per topic, named `guard-<topic>.bats`, with a `# @category fast|slow` tag and the hermetic-env and hermetic-git helpers.
  - Setup and helpers: temp HOME and taint dir, `cd /` in teardown, `decide`/`expect` helpers.
  - Titles: a topic prefix (`worktree taint: …`).

## Name-Pattern Audit

No endpoint, flag, config key or exported function is added. The new names are internal or belong to tests.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `_scratch_roots` | helper | `_worktree_root`, `_rel_under` | `hooks/guard-trusted-writes.py:404-478` | Consistent |
| `_under_worktree` | predicate | `_rel_under`, `_verified_worktree` | same file, `:404`, `:480` | Consistent |
| `_in_own_scratch` | predicate | `_is_soft_path`, `_is_hard` | same file, `:413`, `:540` | Acceptable: `_in_` for membership, not `_is_`; reads clearly |
| `CLAUDE_JOB_DIR`, `CLAUDE_CODE_TMPDIR` (read) | environment | `CLAUDE_CONFIG_DIR`, `CC_WEB_TAINT_DIR` | same file, `:222`, `:363` | Consistent: Claude Code's own names; empty falls back like unset |
| `transcript_path` (read) | hook input | `session_id`, `agent_id` | same file, `:794`, `:828` | Consistent: absent means the old layout is not tried |
| `guard-scratch-pass.bats` | test file | `guard-subagent-deny.bats`, `guard-trusted-writes.bats` | `test/hooks/guard-*.bats` | Consistent |
| `scratch: …` titles | test titles | `worktree taint: …` | `test/hooks/guard-trusted-writes.bats:941-1184` | Consistent |
| `decide`, `expect` | test helpers | the same two names | `test/hooks/guard-subagent-deny.bats:33-54` | Consistent; argument order differs because the subject is a path |

## Findings

#### 1. The refusal and the tool-map row now disagree on file names in the scratchpad, and the row's version leads to a second refusal

**Severity:** Inconsistent
**Location:** `guides/sandbox-tool-map.md:44`; `hooks/guard-trusted-writes.py:319-322`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence**, tool map:
> (in the session's scratchpad, where the guard does not ask about a Write; under `$TMPDIR` it can, if the file is named `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md` or `*.mdc`, or is below a folder named `.claude`, …) and pass it by path.

**Evidence**, refusal:
> "in `git commit -F <file>`. Keep that file in this session's scratchpad, not named "
> "CLAUDE.md, CLAUDE.local.md, AGENTS.md or *.mdc and not below a folder named .claude, "
> "skills, memories, commands or agents: anywhere else a Write to such a path can ask too. "

Both texts describe one recovery: write the prose to a file, then pass that file by path in Bash. Before this branch both ruled out policy-like names. Now the row says such a name is fine in the scratchpad, while the refusal still forbids it.

The refusal's advice is right, because the second step is a Bash command and Bash is still judged by its text. I ran the guard as a subagent in a marked session (`S` is the scratchpad):

| Command | Answer |
|---|---|
| Write `S/AGENTS.md` | no opinion |
| `git commit -F S/AGENTS.md` | no opinion |
| `git commit -F S/AGENTS.md > S/log` | **deny** |
| `cp S/AGENTS.md S/b` | **deny** |
| `git commit -F S/msg.txt > S/log` | no opinion |

An agent that follows the row can therefore be refused again. The refusal keeps the right rule but gives a reason that no longer supports it. "Anywhere else a Write … can ask" does not explain why the name matters inside the scratchpad.

**Recommendation:** Restore the name restriction in the row and give both texts the same reason. For example: "Keep that file in this session's scratchpad, and do not give it one of these names or put it below one of these folders: a Bash command that names such a path can be refused again, and outside the scratchpad the Write can ask too." This also settles fact-check Claim 28 ("anywhere else" is too wide).

#### 2. The guard's header still says, without exception, that a subagent's file tools ask

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:152-153`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> `one session (2026-12-23). A deny lets nothing through that the ask stopped. The`
> `file tools still ask, in a subagent too: there the target is known. Reasons and`

This was true before the branch, and the branch made it incomplete. A subagent's Write in the scratchpad now gets no opinion, which the new tests check with `agent_id` set. The same header states the exception 60 lines earlier, so it now holds both a rule and an unmarked exception.

**Recommendation:** Write "The file tools still ask, in a subagent too, outside the session's scratch folders (Scratch, above)".

#### 3. The new sentence in the cc-isolated guide takes over the "That is" that follows it

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md:207-210`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> since a background agent's prompt can wait unseen; its Edit or Write still asks. Neither
> is asked about an Edit or Write in the session's own scratch folders, unless a git
> worktree is checked out there (the guard's header, "Scratch"). That is
> a *content-provenance* control

"That is a content-provenance control" used to refer to the marker-and-ask mechanism. It now follows the exemption, so it reads as if the exemption were the control.

**Recommendation:** Start the next sentence with "The taint check is a *content-provenance* control". In the same edit, apply fact-check Claim 24 ("unless the file is in a git worktree checked out there").

#### 4. The exemption is described with three different sets of limits

**Severity:** Minor
**Location:** `README.md:160`; `guides/bare-host-hook-wiring.md:203-207`; `guides/cc-isolated-usage.md:207-209`; `guides/sandbox-tool-map.md:44`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- README: "`Edit` and `Write` in the session's own scratch folders pass" (no exception)
- tool map: "in the session's scratchpad, where the guard does not ask about a Write" (no exception)
- bare-host: "do not ask, whatever the file's name, unless it is in a git worktree checked out there"

This groups fact-check Claims 1, 23 and 24 and adds the tool-map row. The worktree exception matters most to an agent, since an unseen prompt there still hangs it. Links, hard links and unreadable folders ask too, but only the header says so. The two usage guides point to the header; the README and the tool map do not.

**Recommendation:** Add the worktree exception to the README and the tool map. Add "links and files it cannot check still ask" to the bare-host bullet, and leave the full list to the header.

#### 5. The new suite does not cover the `path` input key

**Severity:** Informational
**Location:** `test/hooks/guard-scratch-pass.bats:49-52`
**Move:** 3 (test coverage of the input contract)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> `tool_input:{file_path:$f}}`

The hook accepts `file_path` or `path` (`hooks/guard-trusted-writes.py:832`). The earlier exemption has a case for this: `worktree taint: Write, MultiEdit and the path key follow the same rule` (`guard-trusted-writes.bats:1158`). The code is correct: I ran a scratch Write through `path` and it got no opinion.

**Recommendation:** Optional: add one `path` case.

#### 6. The suite is tagged `fast` but uses far more CPU than its nearest sibling

**Severity:** Informational
**Location:** `test/hooks/guard-scratch-pass.bats:2`, `:153-162`
**Move:** 1 (baseline)
**Confidence:** Medium (one run each, load average about 60)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
> `# @category fast`

- **New suite:** 24 of 24 pass, about 87 s of CPU and 140 s elapsed.
- **`guard-subagent-deny.bats`:** 11 of 11 pass, about 23 s of CPU and 34 s elapsed.

`expect` starts the hook six times per path. The `CLAUDE_JOB_DIR` case makes 108 calls and took 33 s. The tag matches the other two guard suites, and I found no written time limit for `fast`. I did not time `guard-trusted-writes.bats`.

**Recommendation:** Keep the tag. If the time matters, run the full tool-by-caller grid on a few paths and one combination on the rest.

## What Looks Good

- All five texts the earlier research listed were updated together, and the README as well.
- My search of skills, workflows, `global-instructions/`, `hooks/wiring.json`, `docs/decisions/` and `docs/constraints.md` found no other text this branch made wrong. The `wiring.json` note speaks only of denies, which are unchanged. The bare-host verify step uses a skill path that still asks.
- The input contract only gains optional reads. A missing or odd `session_id`, `transcript_path`, `CLAUDE_JOB_DIR` or `CLAUDE_CODE_TMPDIR` leaves the old answer.
- Output shapes and the wording of the ask are unchanged.
- The new helpers match `_verified_worktree` in docstrings, error handling and the "as written and resolved" rule.
- The test file follows its siblings' header, tag, helpers, teardown and titles. Its one `skip` is for root, as elsewhere in the suite.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Refusal and tool map disagree on names; the row can lead to a second refusal | Inconsistent | `guides/sandbox-tool-map.md:44`, `hooks/guard-trusted-writes.py:319-322` | High |
| 2 | Header still says a subagent's file tools always ask | Minor | `hooks/guard-trusted-writes.py:152-153` | High |
| 3 | "That is" now points at the exemption | Minor | `guides/cc-isolated-usage.md:207-210` | High |
| 4 | Limits of the exemption differ between texts | Minor | `README.md:160` and three guides | High |
| 5 | No `path` key case | Informational | `test/hooks/guard-scratch-pass.bats:49-52` | High |
| 6 | Heavy for a `fast` suite | Informational | `test/hooks/guard-scratch-pass.bats:2` | Medium |

## Overall Assessment

The change fits the hook's conventions and breaks no consumer. The code, its input handling and its tests follow the pattern of the earlier worktree exemption. The problems are in the wording, and all can be fixed in place. Finding 1 should be fixed before the owner sees the branch, because agents act on that text and one version of it can get them refused twice. Findings 2 to 4 are one-line edits.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a report in the api-consistency-reviewer format, returned as the final message, covering whether every document and message that describes when the guard asks agrees with the code, and whether the new code and tests follow this hook's own conventions."
- Answered: yes, the texts mostly agree with the code (findings 1 to 4 are the exceptions), and the code and tests follow the conventions
- Out of scope: correctness of the scratch check against bypasses (security critic); the plan, research and pre-mortem wording already covered by the fact-check; `docs/working/` and `docs/reviews/`, which I left out of the repo-wide search
- Escalate: nothing
