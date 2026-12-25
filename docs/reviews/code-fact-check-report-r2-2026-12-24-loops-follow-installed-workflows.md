Commit: 331b7dc9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loops-follow-installed-workflows (branch fix/loops-follow-installed-workflows)
**Scope:** `git diff main...HEAD` (merge base 8e7cbff8), without the generated eval prose and the earlier passes' reports
**Checked:** 2026-12-24 (executions 2026-12-25 04:35–04:39 UTC)
**Total claims checked:** 25
**Summary:** 22 verified, 0 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

Execution provenance: `W` is the worktree. `S` is `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loops-follow-installed-workflows/fc3-r2`. Outputs saved to files: `S/new.out`, `S/old.out`, `S/count.out`, `S/show.out`. Where I read a result only on screen, or did not record an exit code, the claim says so. No verdict matches an entry in the tail of the hallucination-pattern log that I read.

---

## Claim 1: FP-226, the drafted entry under the next free number
**Location:** `docs/failure-patterns.md:369`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers form, number, vocabulary and ref; does not establish that no unpushed work elsewhere takes the number.
Apart from the number, the text is the draft at `docs/working/research-2026-12-23-review-briefs-installed-skills.md:97`. FP-225 stands directly above it, and main and every other local branch lack FP-226. `boundary-too-wide` (:64) and `fix-the-path` (:97) are listed vocabulary. Caveat: the schema defines the date as "Date the pattern was recorded", but the entry carries the draft's 2026-12-23. Override row C8 discloses this.
**Evidence:** `docs/failure-patterns.md:64`, `:97`, `:368-369`

## Claim 2: The six new override-log rows
**Location:** `docs/reviews/override-log.md:1255-1260`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the factual statements about code; does not establish the finding and rubric IDs (those files were barred to me) or the decisions' merit.
- C10, "2.6 times its size of 2026-10-12": the two heredocs of `loop_prompt` hold 3020 bytes at dafc0e74 (main's last commit that day), 7805 at 5f6bf457 (2.58x) and 7941 at HEAD (2.63x). Counting the whole function gives 2.51x and 2.55x.
- C8: the symptom string has no "workflow". True.
- C11 and C18: the skill's rule ends at "in claude-workflows only, the checkout's" (`skills/code-review/SKILL.md:50-52`); the prompt goes to `$MAIN_SHA`. True.
- C13: the routers test checks the hand-off, the installed path, the never-follow phrase and the new clause for every routed name. True.

Command: `python3 S/sz.py`, cwd W, 2026-12-25T04:37Z; output read on screen, exit code not recorded.
**Evidence:** `scripts/build-loop.sh:2473`, `test/skills/workflow-routers.bats:103-130`, `S/sz.py`

## Claim 3: Research doc, "What exists"
**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:10-13`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all four bullets; does not establish that `docs/` links from an installed workflow resolve (the doc does not claim it).
Nine routers carry the sentence, and `review-fix-loop.md` opts out with `router: "none — runs only inside pr-prep step 3`. Links are relative (`](../patterns/orchestrated-review.md`, `](../skills/…`). `~/.claude/{workflows,skills,guides,patterns}` all link into `/opt/claude-workflows`, so those links stay installed.
**Evidence:** `workflows/review-fix-loop.md:3`, `skills/code-review/SKILL.md:39-57`

## Claim 4: Counts table (104/19, 98/11, 74/8, 40/3)
**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:19-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers reproduction of the numbers with the doc's own script; does not establish that a read means the loop followed the copy (the doc says so too).
All eight numbers reproduce exactly. The script also prints 1 `branch-strategy.md` and 2 `parallel-worktrees.md` checkout reads that the table leaves out. All 134 listed transcripts are real loop prompts: the matching phrase stands in the first 400 characters of each. The window rolls, so the numbers hold as of this run.
Command: `timeout 110 python3 S/count.py`, cwd W, exit 0, 2026-12-25T04:36:09Z.
**Evidence:** `S/count.out`

## Claim 5: "Invariants"
**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:30-32`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the review-line order, router phrases and `rubric_parse` output; does not cover every rubric shape.
The review line's position is pinned by `grep -A 1 -F "pr-prep's failure-pattern advisory…"` (`test/scripts/build-loop-dispatch.bats`). A small rubric with and without `Skill file:` and `Workflow file:` lines gave identical `rubric_parse` output (`row red R1 fixed…`, `runs ok 1, 3`); output read on screen, 04:37Z, cwd W. The branch changes no gate code: in `build-loop.sh` only a comment and prompt text differ.
**Evidence:** `scripts/lib/rubric-check.sh`, `S/r1.md`, `S/r2.md`

## Claim 6: "Gotchas" and "Choices"
**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:40-51`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stated mechanisms and the H1/H2 paraphrases; does not establish that a model will act on the router's exception.
The prompt's second line is "You are the build loop for $a" (`scripts/build-loop.sh:2476`). `docs/constraints.md:3` (H1) and `:6` (H2, "a missing dependency … refuses and names what went unenforced") support the paraphrases. The "No installed copy" rule can end at the checkout and otherwise says "skip that skill and name the gap", so it has no answer for a missing workflow, as claimed.
**Evidence:** `docs/constraints.md:3`, `:6`, `skills/code-review/SKILL.md:50-57`

## Claim 7: "Plan" and "Failure modes considered"
**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:55-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pins, "no enforcement file" and the regenerated reports; does not judge whether a pre-mortem would be worthwhile.
The enforcement and host-tool patterns (`hooks/live-verify-gate.sh:119`, `:127`) list `devcontainer-config/` files and `scripts/cc-mod-check.sh`, none of them changed here. `check_report_stamp` accepts all five divergent-design reports at HEAD (`S/sz.sh`, 04:37Z, on screen). For the pins see Claims 16 to 19. Caveat: "pinned for every router" means the new sentence must be present; the test does not refuse a second, unqualified offer elsewhere in a router.
**Evidence:** `hooks/live-verify-gate.sh:119-127`, `test/skills/workflow-routers.bats:118-123`

## Claim 8: "No guide says which copy of a workflow a loop follows"; log row 66 "stays true"
**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:62`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers phrase searches over the named places plus `workflows/`, `patterns/` and `docs/decisions/`; does not cover a rule in other words.
I found no contradicting text (paraphrased — no quote available because the claim is an absence of matches). Row 66 says a router's "body names the installed copy", still true. `workflows/review-fix-loop.md:177` ("Which copy runs. The installed script, in claude-workflows too") is about a script and agrees. I found no doc that this change makes wrong. One narrower follow-up search was refused by the write guard because the command named the global instruction file; I dropped that file from it. The first phrase search had already covered the `global-instructions/` folder.
**Evidence:** `docs/decisions/log.md:89`, `workflows/review-fix-loop.md:177`

## Claim 9: "For the dev cycle": what the script prints, sees and misses
**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:85-134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers output shape, the tools seen, the `git show`/`rg`/`cd ~/.claude` limits and the subagent exclusion; does not establish a complete list of misses.
It prints the counts, then one line per loop with start, files and transcript. `SHOW` matches only `cat|sed -n|head|tail|awk`, and `kind()` calls a bare `workflows/NAME.md` "checkout". Caveat: `SHOW` stops at `[^|;&\n]`, so a read such as `sed -n '1,5p;9p' workflows/x.md` or an awk program with `;` or `|` before the path is also missed, and the doc does not name that.
Command as in Claim 4.
**Evidence:** `S/count.py`, `S/count.out`

## Claim 10: "The line above \"Run research-plan-implement\" does the same for the workflow files"
**Location:** `scripts/build-loop.sh:2468-2470`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers position and meaning; does not cover the older sentences of the comment.
Line 2480 ("Follow the installed copy of every workflow…") is directly above "Run research-plan-implement" (:2481).
**Evidence:** `scripts/build-loop.sh:2480-2481`

## Claim 11: the prompt's fallback, "git show $MAIN_SHA:workflows/NAME.md", a commit the branch cannot change
**Location:** `scripts/build-loop.sh:2480`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers expansion on `--start` and `--prompt` and the read from a linked worktree; does not establish what a loop does with relative links in that text.
`resolve_main` sets `MAIN_SHA` with `git rev-parse --verify --quiet "$sha^{commit}"` on the default branch's ref (`scripts/lib/dev-cycle-read.sh:586-587`), a full commit hash, so its content is immutable. The new test matches the expanded hash (`$M`, from `git rev-parse main`) in both modes and passes. `git show <main sha>:workflows/review-fix-loop.md` in W exited 0 (04:37:57Z).
**Evidence:** `scripts/lib/dev-cycle-read.sh:576-598`, `S/show.out`, `S/new.out`

## Claim 12: the new prompt line agrees with the rest of the prompt
**Location:** `scripts/build-loop.sh:2480`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the marker form, the line's place and the skill rule; does not establish how a model weighs overlapping rules.
"handoff: stopped: REASON" is the form the marker list defines. Two caveats, neither a contradiction:
- The marker list's stop conditions ("adding a dependency, a symlink…, an edit these rules forbid, or a --check refusal") do not name a missing workflow; the older wait rule also states its own stop outside that list.
- In the fallback, "the files it links from the same commit" includes the code-review skill that pr-prep links, while :2482 sends a missing code-review skill to the "No installed copy" rule. If both are missing, two rules apply. The research doc and row C18 record the difference.
**Evidence:** `scripts/build-loop.sh:2480-2482`, `:2494`

## Claim 13: the ready line names the installed `review-fix-loop.md` and its exit conditions
**Location:** `scripts/build-loop.sh:2492`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the path and the section's existence in the installed copy; does not compare the two copies' text.
The prompt prints `~/.claude/workflows/review-fix-loop.md` literally, since a heredoc does not expand `~`. The installed file has "### Exit conditions (iterations 1–3)" at :61. The pin passes on `--start` and `--prompt` (command in Claim 17).
**Evidence:** `/opt/claude-workflows/workflows/review-fix-loop.md:61`, `S/new.out`

## Claim 14: the nine routers' "or, except in a build loop, this repo's own file when working inside claude-workflows"
**Location:** `skills/pr-prep/SKILL.md:19-21` and the same sentence in the eight others
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers presence in all nine, each with its own name, and agreement with the prompt; does not establish that a loop's subagent recognises itself as in a build loop (the prompt's "tell each subagent you start the same" is there for that).
All nine pass the folded-text check. A person's session keeps the offer.
**Evidence:** `test/skills/workflow-routers.bats:118-123`, `S/new.out`

## Claim 15: rubric.md, "So does a build loop's `Workflow file: ...` line, after any `Skill file:` line, when its prompt calls for one."
**Location:** `skills/code-review/references/rubric.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the prompt; does not establish an order between this line and the `Fix-commit drift check:` line, which neither text gives.
The prompt says "under its Scope line after any "Skill file:" line": same place, same order.
**Evidence:** `scripts/build-loop.sh:2480`, `skills/code-review/references/rubric.md:61-67`

## Claim 16: "This catches a bare, ./ or worktree path; not a name with _ or in a subfolder, nor a second path joined to a good one with no space."
**Location:** `test/scripts/build-loop-dispatch.bats:150-151`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each case the comment names; does not establish that the list of blind spots is complete.
I ran the test's two patterns over one line per case. Bare, `./`, absolute worktree, parenthesised, single-quoted and other-commit paths are caught. `workflows/a_b.md`, `workflows/s/a.md` and `~/.claude/workflows/a.md,workflows/b.md` pass unseen, as stated. Unnamed blind spot: `workflows//a.md` also passes; the sibling skills test does name its `//` case. Run inline in zsh, cwd W, 04:37Z; on screen, exit code not recorded.
**Evidence:** `test/scripts/build-loop-dispatch.bats:150-154`

## Claim 17: the prompt tests' names and comments; they fail on the old text
**Location:** `test/scripts/build-loop-dispatch.bats:120-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ready-line test and the new test against HEAD and main's text; does not show that each pinned phrase fails alone.
Both pass on HEAD. With the branch's tests over a `git archive main` tree, both fail for the right reason: the ready line shows the relative path, and the line above "Run research-plan-implement" is the Merge policy line. "Directly above the first line that sends the loop to a workflow" matches the prompt.
Command: `timeout 170 bats -f 'installed workflows|allows the ready marker|takes the rules that judge' test/scripts/build-loop-dispatch.bats`, in W (04:36:34Z) and `S/old` (04:36:40Z). Exit codes were not recorded; the TAP lines are in the files.
**Evidence:** `S/new.out`, `S/old.out`

## Claim 18: routers test comment ("Line breaks folded, since the sentence wraps") and its failure on the old text
**Location:** `test/skills/workflow-routers.bats:118-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all nine routers on both texts; does not cover a second offer elsewhere in a router.
Passes on HEAD; on main's text it lists all nine as "offers this repo's own file without 'except in a build loop'".
Command: `timeout 60 bats -f 'hands off to the installed' test/skills/workflow-routers.bats`, same two directories and run as Claim 17.
**Evidence:** `S/new.out`, `S/old.out`

## Claim 19: "the rubric format places the build loop's Workflow file line"
**Location:** `test/skills/review-fix-discipline.bats:164-167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the sentence's presence; does not check its position in rubric.md.
Passes on HEAD; fails on main's text with "rubric.md does not place the Workflow file line".
Command: `timeout 60 bats -f 'Workflow file line' test/skills/review-fix-discipline.bats`, same run as Claim 17.
**Evidence:** `S/new.out`, `S/old.out`

## Claim 20a: "Size: 71 code lines against main"
**Location:** commit 5f6bf457 (message)
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count at that commit with step 1a's command; does not affect the size gate (400).
The count is 73. The next commit's message already corrects it ("says 71 code lines; the count was 73"), and history here is add-only, so nothing is left to change.
Command: `git diff --numstat main...5f6bf457 -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk …`, cwd W, about 04:37Z; output read on screen, exit code not recorded.
**Evidence:** commit 5f6bf457, `/home/node/.claude/workflows/pr-prep.md:88-92`

## Claim 20b: the rest of 5f6bf457's message
**Location:** commit 5f6bf457 (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers nine routers, prompt and comment only, FP-226 as drafted, and tests failing on the old text; the failure was run with HEAD's tests, not that commit's own version of the new test.
**Evidence:** `git show --stat 5f6bf457`, `S/old.out`

## Claim 21a: 9bc367ce's message (fallback, subagents, rubric place, only prompt text, "83 code lines")
**Location:** commit 9bc367ce (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed change, the size and the earlier wording; does not cover how the reports were made (21b).
The size count gives 83 (command as in 20a). 5f6bf457's prompt did allow the branch's copy: "ending "; the branch could have edited it" when PATH is in your worktree". `build-loop.sh` changes by one line. The divergent-design router did change, which alters the `skill` hash that stamps compare.
**Evidence:** `git show 5f6bf457:scripts/build-loop.sh`, `test/skills/runner-contract.bash:207-237`

## Claim 21b: "generated again with test/skills/generate-reports.bash, one run each"
**Location:** commit 9bc367ce (message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that five reports, transcripts and stamps changed together and the stamps are fresh; does not establish the number of runs.
The committed files keep only the last run. The author's session transcript would be needed.
**Evidence:** `git show --stat 9bc367ce`

## Claim 22a: 331b7dc9's message ("No code, prompt, skill or test changes", "diff of 1450 KB, nearly all regenerated eval output", 83 lines)
**Location:** commit 331b7dc9 (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file list, the size and the refusal's arithmetic; does not establish that the check was actually run.
All nine changed files are under `docs/`. `5f6bf457..9bc367ce` is 1,485,126 characters, which is 1450 at `len(diff)//1024`, over the 192 KB default; about 46 KB of it lies outside the eval output. The size count is 83. The message mentions only a wording fix in one override row; the commit also adds the sixth row (C18).
**Evidence:** `scripts/lite-review.py:297-309`, `git diff --name-only 9bc367ce 331b7dc9`

## Claim 22b: "Pass 2 read the whole branch … with three fact-check runs, security and API consistency. It raised one amber"
**Location:** commit 331b7dc9 (message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that r1, r2, r3, a merged fact-check, a security and an API-consistency report are in the commit; does not establish their content.
My brief bars me from opening those files. The orchestrator can check them against the rubric. The doc fix the message describes is in the diff.
**Evidence:** `git diff --name-only 9bc367ce 331b7dc9`

---

## Claims Requiring Attention

### Incorrect
- **Claim 20a** (commit 5f6bf457): says 71 code lines, the count is 73; already corrected in 9bc367ce's message, no action left.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
- **Claim 21b** (commit 9bc367ce): "one run each" needs the author's transcript.
- **Claim 22b** (commit 331b7dc9): pass 2's makeup and single amber need the review files I was told not to read.

Caveats on Verified claims a critic may want: 9 (the script also misses quoted `;` or `|` before a path), 12 (two rules when both a workflow and the code-review skill are missing), 16 (`workflows//a.md` is an unnamed blind spot).

## Goal-Alignment Note

- **Success criterion:** a returned report in the code-fact-check skill's format, every claim with a verdict, confidence, evidence with path:line, and a Legibility-target.
- **Answered:** all seven items of the fact-check brief. The pinned tests fail on main's text and pass on the branch's. The new prompt line, the routers and rubric.md agree. The research doc's counts reproduce exactly. I found no guide the change makes wrong. Some evidence is a commit or a scratch output file, where no path:line exists.
- **Out of scope:** the generated eval prose, the earlier passes' reports, full test suites, `scripts/confine-tests.sh --probe`, and whether loops obey the new text in practice. I saved no report file and left the hallucination log untouched; the one Incorrect is a miscount, not a fabrication.
- **Escalate:** nothing blocking. The brief's Status line is still open, as expected before the loop's final change.
