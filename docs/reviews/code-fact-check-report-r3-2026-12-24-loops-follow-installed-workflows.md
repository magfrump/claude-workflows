Commit: 331b7dc9

# Code Fact-Check Report

**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-24-loops-follow-installed-workflows`
**Scope:** `git diff main...HEAD` (full branch), without the excluded review files and the machine-written eval prose
**Checked:** 2026-12-24 (container clock 2026-12-25 04:40-04:43 UTC)
**Total claims checked:** 23
**Summary:** 21 verified, 0 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

The one Incorrect claim is a line count in the first commit's message. A later commit already corrects it. Nothing in the prompt, routers, rubric, tests or research doc was refuted.

Short fields share a line to stay under the length limit. For executed claims, cwd is the worktree unless stated. FC = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loops-follow-installed-workflows/fc3-r3`; outputs are under `FC/logs/`.

---

## Claim 1: FP-226 entry (form, number, content)

**Location:** `docs/failure-patterns.md:369` · **Type:** Reference / Configuration · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers number, schema form, vocabulary, and match with the draft; does not establish that its date follows the schema's "Date the pattern was recorded" (it keeps the draft's 2026-12-23, which override row 1 says).
It is the draft at `docs/working/research-2026-12-23-review-briefs-installed-skills.md:97` with NNN set to 226. The previous last entry is FP-225, and main has no FP-226. `boundary-too-wide` (`:64`) and `fix-the-path` (`:97`) are existing categories. The ref is tracked.
**Evidence:** `docs/failure-patterns.md:368-369`

## Claim 2: Override rows: the prompt is "2.6 times its size of 2026-10-12"

**Location:** `docs/reviews/override-log.md:1256` · **Type:** Configuration · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** Medium · **Verification mode:** executed
**Scope:** Covers the ratio against 1904d0218 (2026-10-12 23:57 -0700); does not establish "grows with each fix" for every fix.
Heredoc text is 7941 characters against 3020 (2.63). The whole function is 8096 bytes against 3175 (2.55). Main's is 7081 bytes.
**Evidence:** `bash FC/b.sh FC`, exit 0, 2026-12-25T04:42Z, `FC/logs/b.txt`; `scripts/build-loop.sh:2473`

## Claim 3: The other five override rows' statements about code

**Location:** `docs/reviews/override-log.md:1255-1260` · **Type:** Behavioral / Reference · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers what the rows say about files, tests and the brief; does not establish their rubric row IDs or pass numbers (those files were excluded from this read).
- The routers test holds the key phrases in all nine.
- The code-review skill's rule can end at the checkout: "in claude-workflows only, the checkout's" (`skills/code-review/SKILL.md:52`).
- The prompt's missing-skill sentence is on main already.
- The research doc has the "To file" bullet the last row cites.
**Evidence:** `test/skills/workflow-routers.bats:114-123`, `skills/code-review/SKILL.md:50-57`

## Claim 4: Research doc, "What exists"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md`, "What exists" · **Type:** Behavioral / Architectural · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the old relative path, the nine old router sentences, review-fix-loop's missing router, and that links to skill, guide, pattern and workflow files resolve from the installed folder; does not establish that every link does.
Workflows also link `../docs/...` (five links to `docs/decisions/` and `docs/reviews/`). Those do not exist beside the installed copy. The doc's sentence does not name docs links, so it stands.
**Evidence:** `FC/logs/b.txt` ("link targets"; command as Claim 2); `scripts/build-loop.sh:2492` on main

## Claim 5: The "How often it happened" table (104/19, 98/11, 74/8, 40/3)

**Location:** same doc, `:17` and the table under it · **Type:** Configuration · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the eight numbers as the doc's own script prints them now; does not establish that each read means the loop followed that copy (the doc says so too). True as of the run time, since the 30-day window moves.
The script, extracted verbatim, gave the same eight numbers. It also prints `branch-strategy.md` (1) and `parallel-worktrees.md` (2) as checkout reads, which the table leaves out.
**Evidence:** `python3 FC/check.py`, exit 0, 2026-12-25T04:40:34Z, `FC/check.out`

## Claim 6: "a rubric with and without it parses the same"; the gate's checks do not change

**Location:** same doc, `:32` · **Type:** Invariant · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers `rubric_parse` on one real rubric with the line directly under Scope; does not establish the printing in `rubric_lines` separately (it works from these records).
Both runs gave the same 5 records. In `scripts/` only the prompt text and its comment change. The rubric was fed to the parser and not read.
**Evidence:** `bash FC/a.sh FC`, exit 0, 2026-12-25T04:41Z, `FC/p1`, `FC/p2`; `scripts/lib/rubric-check.sh`

## Claim 7: The other invariants, and "Choices"

**Location:** same doc, "Invariants" and `:47-51` · **Type:** Behavioral / Architectural · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers the review line's position, the router pins, "the second line of a loop's prompt", and the H1/H2 and "No installed copy" readings; does not establish that a model will act on the routers' exception.
- The prompt's line 2 is "You are the build loop for $a" (`scripts/build-loop.sh:2477`).
- The review line (`:2482`) follows the line naming the loop (`:2481`), and the new line (`:2480`) is above both.
- H1 and H2 say what the doc attributes to them (`docs/constraints.md:3`, `:6`).
- The code-review rule's last step is "skip that skill and name the gap", so it has no answer for a missing workflow.
**Evidence:** `scripts/build-loop.sh:2477-2482`, `docs/constraints.md:3-6`, `skills/code-review/SKILL.md:50-57`

## Claim 8: "Failure modes considered" and "not triggered ... no enforcement file"

**Location:** same doc, `:60` · **Type:** Behavioral · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers what the tests refuse and pin, and that no changed file is in `enforcement_files()`; does not establish that pins catch a contradicting sentence added elsewhere.
Path mutations are in Claim 17. The "your copy is your work" sentence, the fallback line and all nine routers are pinned. `enforcement_files()` lists container config files only (`devcontainer-config/cc-isolated.sh:146`).
**Evidence:** `FC/logs/mut.txt`, `test/scripts/build-loop-dispatch.bats`, `test/skills/workflow-routers.bats:114-123`

## Claim 9: "No guide says which copy of a workflow a loop follows ... so none changes"; decision-log row 66 stays true

**Location:** same doc, `:62` · **Type:** Staleness · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** Medium · **Verification mode:** static
**Scope:** Covers the places the doc lists plus `patterns/`, `workflows/` and `skills/dev-cycle`, by grep for "installed copy/file/workflow", "repo's own file/copy" and "loop prompt"; does not exclude a text in other words.
No hit speaks of which workflow copy a loop follows (paraphrased — no quote available because the claim covers absence). Row 66 says a router's "body names the installed copy", which still holds. I found no doc that this change makes wrong.
**Evidence:** `docs/decisions/log.md:89`, `README.md:124`

## Claim 10: "For the dev cycle": what the script prints, sees and miscounts

**Location:** same doc, `:82-134` · **Type:** Behavioral · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the output form and the named blind spots (`git show`, `rg`, `cd ~/.claude && cat workflows/NAME.md` counted as a checkout's); does not establish that the list is complete.
All three behave as stated. One further form is seen by neither column: `cd ~/.claude/workflows && cat pr-prep.md`, because the pattern needs `workflows/` in the path. That undercounts installed reads and never adds a false checkout read. Subagents are left out by the test on the first user message.
**Evidence:** `python3 FC/k.py`, exit 0, 2026-12-25T04:42:47Z, `FC/logs/k.txt`; `FC/check.out`

## Claim 11: Comment above `loop_prompt`: the line above "Run research-plan-implement" "does the same for the workflow files"

**Location:** `scripts/build-loop.sh:2468-2470` · **Type:** Architectural · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers the line's place and that it names the installed copy, not the worktree's; does not establish equal fallbacks (missing workflow: the default branch's commit; missing skill: the "No installed copy" rule).
The new line is `:2480` and "Run research-plan-implement" is `:2481`. The named brief exists.
**Evidence:** `scripts/build-loop.sh:2480-2482`

## Claim 12: Prompt: `git show $MAIN_SHA:workflows/NAME.md` is the default branch's copy, at a commit the branch cannot change

**Location:** `scripts/build-loop.sh:2480` · **Type:** Behavioral / Invariant · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers expansion on `--start` and `--prompt`, the command's working in this worktree, and a non-zero exit when the file is absent; does not establish behaviour in a repo without a `main`, `master` or origin default, where `resolve_main` uses the current branch.
- `MAIN_SHA` is the full ID from `git show-ref --verify --hash "refs/heads/$c"`, then `rev-parse` (`scripts/lib/dev-cycle-read.sh:575-596`, read whole).
- The test compares it with `git rev-parse main` in both modes, and passes.
- In the worktree, `git show` printed three workflows (505, 303 and 545 lines); a missing name exits 128.
- On `--prompt` it is main's commit at that re-dispatch. That differs from "$5, the commit you were dispatched at", the branch tip.
**Evidence:** `FC/logs/b.txt`, `FC/logs/disp-head.txt`, `scripts/build-loop.sh:2257-2297`

## Claim 13: Prompt: the new line agrees with the rest of the prompt

**Location:** `scripts/build-loop.sh:2480`, `:2482`, `:2492` · **Type:** Behavioral · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** Medium · **Verification mode:** static
**Scope:** Covers the `handoff: stopped: REASON` form, the installed path in the ready line, and the line's place in the rubric; does not establish a single rule for a missing code-review skill.
- The stopped form matches. The marker's own list of stop conditions does not name a missing workflow, but the wait and merge rules also stop from outside that list.
- Residue: after a workflow fallback, `:2480` takes "the files it links from the same commit", while `:2482` sends a missing code-review skill to the rule that can end at the checkout. The research doc and the last override row both record this difference.
**Evidence:** `scripts/build-loop.sh:2480-2494`

## Claim 14: rubric.md: "So does a build loop's `Workflow file: ...` line, after any `Skill file:` line, when its prompt calls for one."

**Location:** `skills/code-review/references/rubric.md:67` · **Type:** Reference · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers agreement with the prompt ("under its Scope line after any "Skill file:" line"); does not fix the order between this line and a `Fix-commit drift check:` line, since both go "after any `Skill file:` line".
**Evidence:** `skills/code-review/references/rubric.md:60-67`, `scripts/build-loop.sh:2480`

## Claim 15: The nine routers: "or, except in a build loop, this repo's own file when working inside claude-workflows"

**Location:** `skills/pr-prep/SKILL.md:20` and the eight other routers (`skills/divergent-design/SKILL.md:43`) · **Type:** Behavioral · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the sentence in all nine, the kept never-follow line, and a person's session keeping its choice; does not establish that a subagent knows it is in a build loop (the prompt covers that).
All 7 router tests pass.
**Evidence:** `bats test/skills/workflow-routers.bats`, exit 0, 2026-12-25T04:41Z, `FC/logs/routers-head.txt`

## Claim 16: The changed and new tests pass on the branch and fail on main's text

**Location:** `test/scripts/build-loop-dispatch.bats`, `test/skills/workflow-routers.bats:102`, `test/skills/review-fix-discipline.bats:164`; research doc Plan step 1; message of 5f6bf457 · **Type:** Behavioral · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the four changed or new cases on both texts; does not cover the full suites.
On the branch, 4 of 4 filtered dispatch cases, 7 of 7 router cases and the rubric case pass. With HEAD's tests over main's files, these fail, each for its intended reason:
- the ready-line case
- the new prompt case
- the router hand-off case (all nine routers named)
- the rubric case
**Evidence:** `bats -f ...` in the worktree (exit 0, 04:41:20Z) and in `FC/old` (exit 1 for each file, 04:41:26Z); `FC/logs/{disp,routers,rfd}-{head,old}.txt`

## Claim 17: Path-test comment: "catches a bare, ./ or worktree path; not a name with _ or in a subfolder, nor a second path joined to a good one with no space"

**Location:** `test/scripts/build-loop-dispatch.bats`, the comment above the `grep -oE` in the new test · **Type:** Behavioral · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the six named forms, each inserted in a copy of the prompt; does not establish that these are the only misses (a path with no `.md` is also unseen, though the comment speaks only of `workflows/NAME.md`).
Bare, `./` and `$DIR/` paths each failed the test with "not the installed path". The underscore, subfolder and joined forms each passed.
**Evidence:** `bash FC/m.sh FC`, cwd `FC/mut`, exit 0, 2026-12-25T04:42:12Z, `FC/logs/mut.txt`

## Claim 18: Test comments and names ("directly above the first line that sends the loop to a workflow"; "Line breaks folded, since the sentence wraps")

**Location:** `test/scripts/build-loop-dispatch.bats`, `test/skills/workflow-routers.bats:117-123`, `test/skills/review-fix-discipline.bats:164` · **Type:** Behavioral · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers what each name and comment says the test checks; does not establish more than sentence presence.
No earlier prompt line names a workflow. The router sentence wraps in every router, and `tr '\n' ' '` folds it.
**Evidence:** `scripts/build-loop.sh:2476-2481`, `test/skills/workflow-routers.bats:114-123`

## Claim 19: "Size: 71 code lines against main"

**Location:** commit message of 5f6bf457 · **Type:** Configuration · **Legibility-target:** for-author
**Verdict:** Incorrect · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers that commit's count by step 1a's command; does not affect the size gate (limit 400).
Step 1a's command gives 73 at 5f6bf457. The message of 9bc367ce already says so: "The previous commit's message says 71 code lines; the count was 73." The message is in history that only-add-commits rules keep fixed, so nothing is left to change in files. This resembles logged patterns of wrong tallies in commit messages; it is a miscount, not a fabricated symbol.
**Evidence:** `bash FC/a.sh FC`, exit 0, 2026-12-25T04:41Z (output: 73, 83, 83); command from installed `workflows/pr-prep.md:91`

## Claim 20: "Size: 83 code lines against main" (both later commits), and "the count was 73"

**Location:** commit messages of 9bc367ce and 331b7dc9 · **Type:** Configuration · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the three counts by step 1a's command; does not cover lines it leaves out (docs, eval output).
**Evidence:** as Claim 19

## Claim 21: Commit statements about content

**Location:** commit messages of 5f6bf457, 9bc367ce, 331b7dc9 · **Type:** Behavioral · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the statements listed here; does not cover the review-pass history (Claim 23).
- "The first wording could end at the branch's copy": 5f6bf457's prompt used the "No installed copy" rule and spoke of "PATH is in your worktree".
- "In scripts/build-loop.sh only the prompt's text changes" (9bc367ce): one prompt line. 5f6bf457 changes the prompt and its comment.
- "No code, prompt, skill or test changes in this commit" (331b7dc9): docs files only.
- Drift check refused, "diff of 1450 KB, nearly all regenerated eval output": the diff is 1450 by `len(diff)//1024`, over the 192 default (`scripts/lite-review.py:298`, `:308`). About 97% of it is under the eval output folder.
- "the brief asks only that the loop says so and does not fall back quietly": acceptance criterion 3 says that.
**Evidence:** `FC/logs/b.txt`; `bash FC/a.sh FC` as Claim 19; `scripts/lite-review.py:298-309`

## Claim 22: "The router change made the five stored divergent-design eval reports stale; generated again"

**Location:** commit message of 9bc367ce; research doc Plan step 2 · **Type:** Staleness · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the five skill-arm reports; does not cover the five `no-workflow` baseline reports, whose stamps keep the old skill hash and are not in the diff.
`check_report_stamp` compares the `skill` line, which changed with the router. It now passes for all five fixtures.
**Evidence:** `FC/logs/b.txt` ("stamps now"), `test/skills/runner-contract.bash:231-285`

## Claim 23: "one run each"; "Pass 2 ... with three fact-check runs, security and API consistency. It raised one amber"

**Location:** commit messages of 9bc367ce and 331b7dc9 · **Type:** Reference · **Legibility-target:** for-orchestrator-synthesis
**Verdict:** Unverifiable · **Confidence:** High · **Verification mode:** static
**Scope:** Covers nothing beyond file names (three fact-check replicate files, one security and one API review are in the branch); does not establish counts, severities or how many eval runs were made.
The files that hold this were excluded from my read, and stored output does not record discarded runs (paraphrased — no quote available because the source files were out of bounds).
**Evidence:** `git diff --stat main...HEAD`

## Claims Requiring Attention

### Incorrect
- **Claim 19** (commit 5f6bf457's message): says 71 code lines; the command gives 73. Already corrected in 9bc367ce's message. The history cannot be edited, so no file change is needed.

### Stale
- None.

### Mostly Accurate
- None.

### Unverifiable
- **Claim 23** (commits 9bc367ce, 331b7dc9): needs the rubric and pass reports, which the orchestrator holds.

## Goal-Alignment Note

- **Success criterion:** "a returned report in the code-fact-check skill's format, every claim with a verdict, confidence, evidence with path:line, and a Legibility-target."
- **Answered:** all seven points of the brief, with the tests run on both texts. A few commit-level claims cite commits or output files because they have no file line.
- **Out of scope:** the excluded review files, the regenerated eval prose, and full test suites. The hallucination log gets no entry: Claim 19 is a miscount, and the run was read-only.
- **Escalate:** nothing blocks. Two caveats to weigh, neither an error: the prompt's two fallback rules differ for a missing code-review skill (Claim 13, already logged for deferral), and the dev-cycle script does not see `cd ~/.claude/workflows && cat NAME.md` (Claim 10).
