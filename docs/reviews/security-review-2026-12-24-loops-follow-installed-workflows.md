Commit: 331b7dc9

# Security Review — fix/loops-follow-installed-workflows

**Scope:** `git diff main...HEAD` at 331b7dc9 (full branch; the generated eval prose was only searched for secrets, not reviewed)
**Date:** 2026-12-24
**Based on:** fc3-summary.md (Stage 1 fact-check, k=3)

## Trust Boundary Map

```
B1 (moved): [branch's workflows/*.md, agent-writable] → [loop_prompt rule, scripts/build-loop.sh:2480] → [steps the loop is built and reviewed by]
B2 (new):   [default branch commit $MAIN_SHA]         → [git show fallback plus "Workflow file:" line] → [the same steps, when no installed file]
B3 (moved): [branch's workflows/*.md]                 → [nine routers' "except in a build loop"]       → [steps a routed session follows]
B4:         [eval run event streams]                  → [generate-reports.bash]                        → [committed transcripts]
```

S1: worktree workflow files — runtime-mutable — UNTRUSTED as review or build rules; trusted as the thing under review
S2: installed files (`~/.claude/workflows` → `/opt/claude-workflows`; the installed `pr-prep.md` is root-owned, mode 0444) — deploy-time — trusted as rules (H1)
S3: `$MAIN_SHA` — fixed at dispatch — trusted as fallback rules: later commits on the loop's branch do not change what that hash names
S4: `$a`, `$br` and the other heredoc values — not changed by this diff
S5: eval transcripts — machine-written — data only

The diff narrows B1 and B3: the source of a loop's rules moves from S1 to S2, with S3 as a disclosed fallback. The control is an instruction to a model, not an enforced check. That fits S1's "honest slips by a same-uid loop", and the brief puts the merge gate's checks out of scope.

## Findings

No findings.

Considered and not filed:
- **Missing code-review skill can still end at the checkout's copy** (`scripts/build-loop.sh:2482`, through `skills/code-review/SKILL.md`, "No installed copy"). This sits on H1's subject, but it is already on main, the `Skill file:` line discloses it, and it is deferred in `docs/reviews/override-log.md` and listed under "To file" in the research doc. This branch does not widen it.
- **Eval transcripts carry the owner's git identity.** The dd2 and dd3 `.transcript.jsonl` files hold a fixture's reflog line with the owner's commit email. The same address is already on main in `devcontainer-config/devcontainer.json` and is the author of HEAD, so nothing new is disclosed. My pattern search of the added eval lines (Anthropic and GitHub token prefixes, `oauth`, `api_key`, `bearer`, `password`, `refresh_token`) matched only `"apiKeySource":"none"`.

## Untested bypass candidates

For the rule in the prompt and routers (B1, B3), ways an honest loop could still follow S1:
- **A subagent that is not told the rule.** It does not see the loop's prompt, so a router's "except in a build loop" may not register. The prompt's "tell each subagent you start the same" covers it by instruction. Untested: needs a live loop.
- **A bare `workflows/NAME.md` in the router's bold text, read after `cd $DIR`.** The same sentence names the installed path and the exception. Untested: model behaviour.
- **A relative link inside an installed workflow, resolved against the worktree instead of the file's own folder.** The prompt covers linked skill, guide and pattern files. Untested: model behaviour.

The research doc's post-release transcript count would show direct checkout reads by the loop itself. By its own account it does not count subagents. For the test that guards the prompt's paths, the fact-check summary already covers the forms it misses.

## Endorsement Claims

- **Claim:** the `--start` and `--prompt` outputs both carry the installed-copy rule, with the fallback pinned to the dispatch-time default-branch hash.
  **Location:** `scripts/build-loop.sh:2480`
  **Evidence:** executed
  **Verified:** ran the new test in `test/scripts/build-loop-dispatch.bats` by filter; it passed.
  **Not verified:** that a running loop obeys the text.
- **Claim:** each of the nine routers limits the repo's-own-file option to sessions that are not build loops.
  **Location:** `skills/*/SKILL.md`, "Hand off to the workflow"
  **Evidence:** executed
  **Verified:** ran the router hand-off test in `test/skills/workflow-routers.bats`; it passed. Read all nine changed sentences.
  **Not verified:** how a subagent with no loop prompt reads the exception.
- **Claim:** the added heredoc text introduces no command substitution; its one expansion is `$MAIN_SHA`.
  **Location:** `scripts/build-loop.sh:2480`
  **Evidence:** read-static
  **Verified:** read `loop_prompt` whole; the new line has no backtick or `$(`.
  **Not verified:** the code that sets `MAIN_SHA` (the fact-check ran it and saw main's full hash).

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds prompt text, Markdown and tests; the `git show` it names is an instruction to the loop, not a call the script makes.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| — | none | — | — | — | — |

## Overall Assessment

No findings within the code paths read. The change moves a build loop's rules from a source its branch can edit to the root-owned installed copy, which is H1's direction. A missing file leads to a pinned default-branch commit with a disclosure line, or to a stop, and the text forbids falling back to the branch. The remaining risk is whether loops comply, which only post-release observation can show. The follow-up that matters most is the already deferred skill-file fallback.

## Goal-Alignment Note

- **Success criterion:** a returned Markdown report structured per the security-reviewer skill, every finding grounded in quoted lines.
- **Answered:** yes. There are no findings to ground; the claims above name what was run or read.
- **Out of scope:** hostile branch or loop authors (S1), `skills/dev-cycle/`, the merge gate's checks, what the workflows say, the eval output's prose. I did not read the earlier passes' reports, but I did see this branch's six override-log rows, which cite some of their findings.
- **Escalate:** nothing blocks the merge. For the dev cycle: file the research doc's "To file" item (default-branch commit as the fallback for a missing skill file), since it is the remaining path by which a branch's own copy can supply review rules.
