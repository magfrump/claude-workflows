Commit: 9bc367ce

# Security Review — fix/loops-follow-installed-workflows

**Scope:** `git diff main...HEAD` at 9bc367ce, full branch. The eval output was scanned for secrets only, not reviewed as prose.
**Date:** 2026-12-24
**Based on:** fc2-summary.md (merged fact-check, k=3)

### Trust Boundary Map

```
B1 (moved): [workflow text in the loop's worktree] → [loop_prompt line :2480, router exception]        → [steps the loop is built and reviewed by]
B2 (new):   [workflow missing or unreadable]       → [git show $MAIN_SHA:..., plus disclosure line]    → [steps the loop follows]
B3:         [brief path, branch name, tip, sha]    → [unquoted heredoc in loop_prompt]                 → [prompt text]
B4:         [eval run event stream]                → [generate-reports.bash]                           → [committed transcripts]
```

S1: worktree `workflows/`, `skills/` — runtime-mutable — UNTRUSTED as a source of review logic (H1); it is the work under review
S2: `~/.claude/{workflows,skills,guides,patterns}` → `/opt/claude-workflows` — deploy-time, root-owned — trusted as review logic
S3: `$MAIN_SHA:workflows/NAME.md` — git object named by the default branch's full hash — trusted as review logic relative to this branch, which cannot change what that hash names
S4: `$MAIN_SHA` in the new line — a commit hash from the script — trusted for prompt interpolation
S5: eval transcripts — machine-written — not trusted as instructions; checked for disclosure

The diff moves a boundary in the direction H1 asks for. Branch-editable workflow text stops being the loop's instructions and becomes only its work product. Enforcement is by instruction. That fits S1 (honest slips), and the diff does not touch the merge gate's own checks.

### Findings

No findings.

### Primitive sweep

Primitive: interpolation into the unquoted `<<PROMPT` heredoc (added or changed lines only)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/build-loop.sh:2480` (`$MAIN_SHA`, twice) | S4 | full hash, per the fact-check | cleared: the line adds no backtick or `$(`, and `~` is not expanded in a heredoc |
| `scripts/build-loop.sh`, `handoff: ready` line | constant | n/a | cleared: literal path, no new variable |

The new line adds no process execution, fetch or deserialization to the script. The `git show` is text for the loop to run, and its only variable part is a workflow name.

## Untested bypass candidates

These are ways a loop could still end up on its branch's copy. The control is prompt text, so no static check settles how a model behaves.

- A subagent the loop forgets to brief. The routers' "except in a build loop" does not tell a subagent it is in one; the prompt covers this with "tell each subagent you start the same". Not tested: needs a live dispatch.
- A bare `workflows/NAME.md` mention in an installed file (for example `skills/code-review/references/chat-synthesis.md:146`), resolved against the worktree because every command starts with `cd $DIR`. The new line covers it with "each workflow this prompt, a skill or another workflow sends you to". Not tested: same reason.
- A missing code-review skill, where line :2482 points at a rule that can end at the checkout. Read, not exercised; see Escalate.

The post-release script in the research doc measures the second candidate for `Read` and `cat`-like reads. It excludes subagents, so the first stays unmeasured.

### Endorsement Claims

- **Claim:** The installed workflow and code-review skill files the prompt names are not writable by the loop's uid in this container.
  **Location:** `/home/node/.claude/workflows` → `/opt/claude-workflows/workflows`
  **Evidence:** executed
  **Verified:** `ls -ld` shows `dr-xr-xr-x root root` on `/opt/claude-workflows`, its `workflows/` and `skills/code-review`. As `node`, `test -w` on `pr-prep.md` fails.
  **Not verified:** the `~/.claude/workflows` symlink is itself owned by `node`, so a session could repoint it. That takes a deliberate act, which is out of scope under S1.
  **route: code-fact-check**

- **Claim:** The printed prompt carries the installed-copy rule and the `$MAIN_SHA` fallback in both `--start` and `--prompt` modes, and each `workflows/NAME.md` path the test's pattern matches is the installed one or the default branch's commit.
  **Location:** `scripts/build-loop.sh:2480`; `test/scripts/build-loop-dispatch.bats`
  **Evidence:** executed
  **Verified:** ran that one test by filter; it passes.
  **Not verified:** path shapes the test's own comment excludes (names with `_`, subfolders, two paths joined with no space).
  **route: code-fact-check**

- **Claim:** All routed workflow skills carry the "except in a build loop" exception.
  **Location:** the nine changed `skills/*/SKILL.md`; `test/skills/workflow-routers.bats`
  **Evidence:** executed
  **Verified:** all 7 tests in the router file pass.
  **Not verified:** the installed routers, which still have the old wording until the next release (expected).
  **route: code-fact-check**

- **Claim:** A pattern scan of the added eval output found no API key, token or private-key strings.
  **Location:** `test/skills/divergent-design/output/`
  **Evidence:** executed
  **Verified:** grep of added lines for common key, token, JWT and private-key shapes. The only personal data matched was the owner's git email in two transcripts; it is already tracked on main and is the commit author address.
  **Not verified:** secrets in shapes the patterns do not cover.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| – | none | – | – | – | – |

### Overall Assessment

No findings within the code paths read; endorsement claims marked for routing are pending the fact-check's verdict. The change narrows what a branch can influence about its own review. Its failure path is sound by design: it goes to a commit the branch cannot edit and says so, or it stops.

## Goal-Alignment Note

- **Success criterion:** a returned markdown report structured per the security-reviewer skill, every finding grounded in quoted lines.
- **Answered:** yes. Zero findings; the boundaries, the heredoc interpolation, the fallback path, installed-file permissions and committed transcripts were checked. I ran one filtered dispatch test and the router test file, no full suites. While reading the diff's `docs/reviews/override-log.md` I saw this branch's five new rows, which summarize some non-security findings of the earlier pass. I did not open the files you listed as off limits.
- **Out of scope:** hostile branch or loop author (S1), `skills/dev-cycle/`, the merge gate's checks, and what the workflows say.
- **Escalate:** one follow-up, not a change request for this branch. `scripts/build-loop.sh:2482`, already on main, says "If the code-review skill is not installed, follow its "No installed copy" rule". That rule (`skills/code-review/SKILL.md:50`) can end at "in claude-workflows only, the checkout's", which the branch can edit. With no install at all, the new line sends the loop to `$MAIN_SHA` for the files a workflow links, so the two lines can point at different copies of the same skill. The use is disclosed by the `Skill file:` line, and the branch's research doc ("To file, if wanted") and override log already record it as deferred. Because it touches H1, I suggest the dev cycle files it rather than leaving it as optional.
