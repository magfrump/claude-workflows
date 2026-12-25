Commit: 331b7dc9485a3718b7159b9ce2e7216d58da3fca

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loops-follow-installed-workflows (claude-workflows)
**Scope:** `git diff main...HEAD`, without the 2026-12-24 review reports, `self-eval-workflow-routers.md` and the prose of the generated eval output (excluded by shared.md)
**Checked:** 2026-12-24 (runs 2026-12-25 04:36 to 04:38 UTC)
**Total claims checked:** 18
**Summary:** 16 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Executed claims ran in the worktree or in throwaway copies under SCR = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loops-follow-installed-workflows/fc3-r1/`. No claim matches a logged hallucination pattern in the part of the log I read (its first 60 lines).

---

## Claim 1: "FP-226 is the entry drafted in the first unit's research doc" (form and number)

**Location:** `docs/failure-patterns.md:369`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text, the number and the two category tokens; does not establish that the date is the recording day. The schema says "Date the pattern was recorded", and the entry keeps the draft's 2026-12-23; the first new override row discloses this.

The text equals the draft at `docs/working/research-2026-12-23-review-briefs-installed-skills.md:97` with `FP-NNN` filled in. Main's last entry is FP-225 and main has no FP-226. `boundary-too-wide` (:64) and `fix-the-path` (:97) are in the vocabulary.
**Evidence:** `docs/failure-patterns.md:64`, `docs/failure-patterns.md:97`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md:97`

## Claim 2: The six new override-log rows

**Location:** `docs/reviews/override-log.md` (last six rows)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the rows say about code and docs; does not establish the cited finding and rubric IDs (C8, TD1 and so on), whose files I was told not to read.

- "2.6 times its size of 2026-10-12": the prompt text is 7943 bytes at HEAD and 3023 at 8f99a919c (2026-10-12), a ratio of 2.63.
- "holds the sentence's key phrases equal in all nine": the loop over routed names greps each phrase (`test/skills/workflow-routers.bats:113-124`).
- "The sentence is older than the branch": the missing-skill sentence is on main. The research doc does ask the dev cycle to file it.

**Evidence:** `python3 -I SCR/p.py` (cwd: worktree, exit 0, 04:38 UTC; output was not saved to a file, figures quoted above), `scripts/build-loop.sh:2482`

## Claim 3: "How often it happened" table, "Counted with the script under 'For the dev cycle'"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md` ("How often it happened")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all eight counts, as of 2026-12-25 04:36 UTC over a rolling 30-day window; does not establish that the table is the script's whole output.

The doc's own script gave exactly 104/19, 98/11, 74/8 and 40/3. It also printed two rows the table leaves out without saying so: `1 branch-strategy.md checkout` and `2 parallel-worktrees.md checkout`. They do not change the conclusion.
**Evidence:** `bash check.sh` (cwd SCR, exit 0, 04:36:01 UTC), output `SCR/check.out`

## Claim 4: "What exists" (relative path on the ready line, nine routers, links from installed files, "No installed copy")

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md` ("What exists")
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers main's text and link targets; does not cover links into `docs/`. Five of those have no installed target (`divergent-design.md` 2, `pr-prep.md` 2, `review-fix-loop.md` 1), and the doc's sentence, limited to workflow, skill, guide and pattern files, does not claim them.

Every other relative link in the installed workflows resolves under `/opt/claude-workflows` (paraphrased — no quote available because it comes from a link walk over all workflow files). The skill's rule ends "in claude-workflows only, the checkout's" (`skills/code-review/SKILL.md:50-52`).
**Evidence:** `skills/code-review/SKILL.md:50-57`, `/home/node/.claude/workflows/`

## Claim 5: "Invariants" (line order, router form, merge gate unchanged, "a rubric with and without it parses the same")

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md` ("Invariants")
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `rubric_parse` on the worked-example rubric with the line under Scope, with a good and with a malformed "Fact-check runs" line; does not cover a rubric with an unreadable table. A `bad LINE WHY` record prints a line number, which one added line above it would shift.

Both pairs of parses were identical. In `scripts/build-loop.sh` the branch changes only heredoc text and the comment, and `scripts/lib/rubric-check.sh` is untouched.
**Evidence:** `bash SCR/parse.sh` (cwd: worktree, exit 0, 04:37 to 04:38 UTC), outputs `SCR/a.out`, `SCR/b.out`, `SCR/c0.out`, `SCR/c1.out`; `scripts/lib/rubric-check.sh:13-46`

## Claim 6: "Choices" (how a loop is told apart, H1/H2, default branch's commit "at the commit that branch had when the loop was dispatched")

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md` ("Choices", "Gotchas")
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the prompt's second line, the constraint paraphrases and the commit used; does not establish that agents obey the text.

The prompt's line 2 is "You are the build loop for $a" (`scripts/build-loop.sh:2477`). H1 and H2 say what the doc says (`docs/constraints.md:3`, `:6`).
**Evidence:** `scripts/build-loop.sh:2477`, `scripts/lib/dev-cycle-read.sh:575-598`, `docs/constraints.md:3-6`

## Claim 7: "Failure modes considered", "no enforcement file", and "No guide says which copy of a workflow a loop follows"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md` ("Plan")
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the enforcement patterns, the pins named and a grep of the listed places plus `skills/`, `workflows/` and `patterns/`; does not cover older files under `docs/working/`.

No changed path matches `enforcement=` or `host_tools=` (`hooks/live-verify-gate.sh:119`, `:127`). No guide is made wrong. The nearest text, `guides/skill-creation.md:89`, says a router "hands off to `~/.claude/workflows/<name>.md`", and decision-log row 66 says the body "names the installed copy"; both stay true.
**Evidence:** `hooks/live-verify-gate.sh:119-127`, `guides/skill-creation.md:89`, `docs/decisions/log.md:89`

## Claim 8: "For the dev cycle": what the script prints and does not see

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md` ("For the dev cycle")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the output shape (run) and the stated blind spots (read from the script's code); does not establish that every loop will write a `Workflow file:` line.

It prints the counts, then one line per loop with start time, files and transcript. `SHOW` lists only `cat|sed -n|head|tail|awk`, so `git show` and `rg` are unseen. `kind()` calls any path without `.claude/workflows/` or `/opt/claude-workflows/` a checkout's, so `cd ~/.claude && cat workflows/NAME.md` counts as one. The first-message filter leaves out subagents.
**Evidence:** `SCR/check.sh`, `SCR/check.out` (run as in Claim 3)

## Claim 9: "The line above 'Run research-plan-implement' does the same for the workflow files"

**Location:** `scripts/build-loop.sh:2468-2470`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers position and content; does not establish that the rubric line and the workflow line fall back alike (they do not, see Claim 10).

The new line is `:2480`, directly above "Run research-plan-implement" at `:2481`. The brief it cites exists.
**Evidence:** `scripts/build-loop.sh:2468-2481`

## Claim 10: The new prompt line: `git show $MAIN_SHA:workflows/NAME.md` works, names a commit the branch cannot change, and agrees with the rest of the prompt

**Location:** `scripts/build-loop.sh:2480`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers expansion in both modes, reading the object from this loop's worktree, and wording against the ready, skill-file and stopped lines; does not establish agent behaviour, or a workflow file reached through a skill that itself came from a fallback copy.

- `MAIN_SHA` is `git rev-parse --verify --quiet "$sha^{commit}"` of the local default branch (`scripts/lib/dev-cycle-read.sh:586`), a full 40-character commit. The test's `$M` pin passes for `--start` and `--prompt`.
- `git show <main sha>:workflows/pr-prep.md` worked in this worktree although main's tip is not an ancestor of HEAD.
- The stop form matches `:2494`. Caveat: `:2494` lists the stop conditions and does not list this one; the wait rule at `:2496` adds its own stop in the same way, so nothing contradicts.
- Caveat: the next-but-one line keeps "No installed copy" for skill files, and that rule takes a skill's own `workflows/` files from the same fallback copy (`skills/code-review/SKILL.md:53-54`). The override log and research doc record the difference for the skill file, not this linked-workflow case.

**Evidence:** `bats -f 'installed workflows|allows the ready marker' test/scripts/build-loop-dispatch.bats` (cwd: worktree, exit 0, 04:36:26 UTC), output `SCR/bats.out`; `scripts/build-loop.sh:2478-2496`

## Claim 11: rubric.md: "So does a build loop's `Workflow file: ...` line, after any `Skill file:` line, when its prompt calls for one."

**Location:** `skills/code-review/references/rubric.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the prompt's "under its Scope line after any "Skill file:" line"; does not establish an order between this line and a `Fix-commit drift check:` line, since both are placed only "after any `Skill file:` line".

**Evidence:** `skills/code-review/references/rubric.md:61-67`, `scripts/build-loop.sh:2480`

## Claim 12: The nine routers: "or, except in a build loop, this repo's own file when working inside claude-workflows"

**Location:** `skills/pr-prep/SKILL.md:19-21` (and the eight other routers)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all nine sentences and their agreement with the prompt; does not establish that a loop's subagent, which does not see the prompt, knows it is in a build loop (the prompt has the loop tell it).

All nine carry the sentence with their own name, and a person's session keeps the offer. The whole router suite passes (7 of 7).
**Evidence:** `bats test/skills/workflow-routers.bats` (cwd: worktree, exit 0, 04:36 UTC), output `SCR/bats.out`

## Claim 13: The path test's comment: "This catches a bare, ./ or worktree path; not a name with _ or in a subfolder, nor a second path joined to a good one with no space."

**Location:** `test/scripts/build-loop-dispatch.bats:204-205`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each case the comment names; does not establish that the not-seen list is complete: `workflows//a.md` also passes unseen, a case the sibling skills comment does name (`skills//NAME`).

I ran the two greps over sample paths. Bare, `./`, absolute, backticked and `$HOME/x/` paths were caught. `a_b.md`, `sub/a.md` and `~/.claude/workflows/a.md,workflows/b.md` passed, as the comment says. The comment at :195, "directly above the first line that sends the loop to a workflow", also holds.
**Evidence:** `test/scripts/build-loop-dispatch.bats:188-210`; inline grep probe (cwd: worktree, 04:37 UTC; output was not saved to a file, results listed above)

## Claim 14: The pinned tests fail on the old text and pass on the new ("Both changed tests and the new one fail on the old text"; plan step 1)

**Location:** commit 5f6bf457 message; `docs/working/research-2026-12-24-loops-follow-installed-workflows.md` ("Plan")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers HEAD's four pinned tests against main's `build-loop.sh`, routers and `rubric.md`; does not replay the first commit's own version of the tests, or show that each phrase alone would fail.

With main's text, all four fail for the intended reason: the ready line shows `workflows/review-fix-loop.md`; "missing: Follow the installed copy..."; nine "offers this repo's own file without 'except in a build loop'"; "rubric.md does not place the Workflow file line". On the branch all four pass.
**Evidence:** `SCR/old.out` (cwd `SCR/old`, exit 1 each, 04:37:09 UTC; its rubric case failed only in setup, from a partial copy), `SCR/old2.out` (the rubric case again on a full copy, exit 1, 04:37:51 UTC), `SCR/bats.out` (exit 0)

## Claim 15: Commit sizes: "Size: 83", "71 code lines", "the count was 73"

**Location:** commits 5f6bf457, 9bc367ce, 331b7dc9
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the installed pr-prep step 1a command against main's current merge base; the first commit's own "71" is wrong and the second commit's message corrects it, so nothing is left to fix.

The command gives 73, 83 and 83.
**Evidence:** `/home/node/.claude/workflows/pr-prep.md:91` (run in the worktree, 04:37 UTC; output was not saved to a file, figures quoted above)

## Claim 16: "a loop follows the default branch's copy at the commit it was dispatched from"

**Location:** commit 9bc367ce message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which commit is named in each mode; does not question the behaviour, which is right in both.

True for `--start`. On a `--prompt` re-dispatch the loop is dispatched at its own branch tip (`tip="${STATUS[sha]}"`, `scripts/build-loop.sh:2258`; the prompt calls `$5` "the commit you were dispatched at"), while the fallback is `$MAIN_SHA`, the default branch's commit at that moment. The precise version is already in the research doc: "at the commit that branch had when the loop was dispatched". It is only a commit message, so no edit is needed.
**Evidence:** `scripts/build-loop.sh:2258-2260`, `scripts/build-loop.sh:2480`, `scripts/build-loop.sh:2491`

## Claim 17: Other checkable statements in the commit messages

**Location:** commits 5f6bf457, 9bc367ce, 331b7dc9
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the statements below; does not establish "one run each" for the eval reports, or that the drift check was in fact run and refused.

- "diff of 1450 KB, nearly all regenerated eval output": `lite-review.py`'s own formula gives 1450 for 5f6bf457..9bc367ce, 97% of it under `test/skills/divergent-design/output/`. Its limit is 192 KB, so it would refuse.
- "No code, prompt, skill or test changes in this commit" (331b7dc9): it touches nine files, all under `docs/`.
- "The first wording could end at the branch's copy": 5f6bf457's line used the "No installed copy" rule.
- "made the five stored divergent-design eval reports stale; generated again": all five stamps changed only their `skill` hash and now match the tree.

**Evidence:** `scripts/lite-review.py:300-309`, `test/skills/runner-contract.bash:230-237`; `bash SCR/st.sh` (cwd: worktree, 04:37 UTC; output was not saved to a file, result stated above)

## Claim 18: "Pass 2 read the whole branch at 9bc367ce with three fact-check runs, security and API consistency. It raised one amber ... the rubric says so"

**Location:** commit 331b7dc9 message
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only that report files of those kinds exist on the branch; does not establish what they say.

The proof is in the review reports and rubric that shared.md tells me not to read. The orchestrator can check it there.
**Evidence:** `docs/reviews/` (file names only)

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 16** (commit 9bc367ce): "the commit it was dispatched from" is loose for a `--prompt` re-dispatch; the prompt and research doc are precise. No edit needed.

### Unverifiable
- **Claim 18** (commit 331b7dc9): what pass 2 raised; check against the rubric.

### Verified, with a caveat worth a glance
- **Claim 3**: the table leaves out two small rows the script prints (branch-strategy 1, parallel-worktrees 2).
- **Claim 13**: `workflows//NAME.md` is a further path form the test does not see.
- **Claim 10**: a workflow file reached through a fallback copy of a skill has two rules that differ.

## Goal-Alignment Note

- **Success criterion:** "a returned report in the code-fact-check skill's format, every claim with a verdict, confidence, evidence with path:line, and a Legibility-target."
- **Answered:** all seven items of fcbrief.md. The prompt line works in both modes, the pinned tests fail on main's text and pass on the branch's, the counts and sizes reproduce, and no guide is made wrong. For some executed claims (2, 13, 15, 17) the output was not saved to a file, which the skill asks for; the figures are quoted instead.
- **Out of scope:** the earlier passes' reports and the self-eval (not read), the generated eval prose, whether agents obey the prompt, and code-quality judgments. No report was saved and the hallucination log was not changed; no claim called for an entry.
- **Escalate:** nothing blocking. No permission refusals, and no probe of mine is still running.
