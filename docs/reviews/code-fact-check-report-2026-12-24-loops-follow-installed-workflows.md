# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff main...HEAD` (one commit, 5f6bf457)
**Checked:** 2026-12-24
**Total claims checked:** 28 (30 verdicts; claims 13 and 15 are split)
**Summary:** 24 verified, 6 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable
**Commit:** 5f6bf457
**Replication:** k=1 (loop pass, decision 031)

Condensed by the build loop from the checker's returned report. The claims that need attention are in full; the rest are listed.

## Claim 3: "Size: 71 code lines against main"

**Location:** commit 5f6bf457 message
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pr-prep step 1a's count at 5f6bf457; does not establish where 71 came from.
**Legibility-target:** for-author

The command prints 73. Far under the 400 limit either way.

**Evidence:** `workflows/pr-prep.md:91`

## Claim 13b: the things `scripts/lib/rubric-check.sh` reads are table rows and the `Fact-check runs:` line

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parser's list of inputs; does not weaken 13a (the new line changes nothing it prints).
**Legibility-target:** for-author

It also reads headings and code fences.

**Evidence:** `scripts/lib/rubric-check.sh` (`rubric_parse`)

## Claim 15a: "a loop's prompt opens by calling it 'the build loop for' its brief"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:47`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the printed prompt; the conclusion that a loop can be told apart stands.
**Legibility-target:** for-author

The words begin the prompt's second line.

**Evidence:** `scripts/build-loop.sh:2476-2477`

## Claim 17: "the test refuses any `workflows/NAME.md` not under `~/.claude/`"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:59`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the forms tried under claim 27.
**Legibility-target:** for-author

True for every ordinary form tried, false for the contrived ones under claim 27.

**Evidence:** `test/scripts/build-loop-dispatch.bats:149-152`

## Claim 23: with no installed workflow, "choose another copy by the code-review skill's 'No installed copy' rule"

**Location:** `scripts/build-loop.sh:2480`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the rule's text yields for a workflow file; no loop was run without its installed files.
**Legibility-target:** for-author

The rule is written for skills. For a workflow it answers by analogy, ends at the checkout's copy in claude-workflows, and says "skip that skill" when nothing is found, which leaves a loop without an outcome.

**Evidence:** `skills/code-review/SKILL.md:50-57`

## Claim 27: "Every workflows/NAME.md path in the prompt is under ~/.claude/, whatever stands in front of it."

**Location:** `test/scripts/build-loop-dispatch.bats:149`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 21 changes of the prompt in a scratch copy; true of the prompt as it stood, the gap is in what the check would catch later.
**Legibility-target:** for-author

Refused: bare, `./`, worktree, quoted, bracketed and linked paths. Passed: a second path joined with no space, and `~/.claude/workflows/../../…`. Not seen: names with `_`, a subfolder, a double slash, or no `.md`.

**Evidence:** `test/scripts/build-loop-dispatch.bats:149-152`

## Verified claims

Executed: 2 (the tests fail on the old text and pass on the new), 10 (the count table reproduces exactly), 11, 12 (the older pins still hold), 13a (a rubric parses the same with a `Workflow file:` line), 20, 25 (all nine routers carry one sentence), 26 (the rule is one line, directly above the research-plan-implement line), 28.
Static: 1 (only prompt text and a comment change in `build-loop.sh`), 4, 5 (FP-226's form, free number and draft text), 6, 7, 8 (links from installed workflows to skills, guides and patterns resolve; five `docs/` links do not), 9, 14, 15b, 16, 18, 19 (no guide contradicts the change), 21, 22, 24.

## Goal-Alignment Note
- Answered: yes, all six areas named in the brief to the checker.
- Out of scope: whether loops obey the text; the full suites.
- Escalate: claim 23 (decide the missing-copy order and outcome); FP-226 must still be free at merge time.
