Commit: 325e6608

# Code Fact-Check Report

**Commit:** 325e6608
**Replication:** k=1 (loop pass, decision 031)
**Repository:** /workspace (worktree /workspace/.worktrees/wt-2026-12-23-review-briefs-installed-skills)
**Scope:** full branch diff `main...HEAD` of fix/review-briefs-installed-skills (4 files) and its one commit message
**Checked:** 2026-12-23
**Total claims checked:** 26
**Summary:** 21 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Conventions:
- `RD` = `docs/working/research-2026-12-23-review-briefs-installed-skills.md`.
- `S` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills`. `F` = `S/fc1`, which holds my scripts and captured output.
- Unless a claim says otherwise, executed logs carry their timestamp on the first line (2026-12-23, from 23:36 -0800) and end with the exit code.
- `F/cause2.out` and `F/follow.out` carry no timestamp. They ran between 23:31 and 23:36 the same evening.
- Transcripts are reported as counts only.
- No claim matches a pattern in `docs/reviews/hallucination-patterns.md`. The nearest class there is "a measured value the data does not contain", so I recomputed the measured counts from the records.

---

## Claim 1: "2,174 dispatches … Installed 1,586 / A worktree's own 126 / A bare relative path 6"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:10-16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts by first-named reviewer skill file; does not establish that each first-named file was the one the agent opened, nor say anything about the 456 dispatches that name no listed skill file.
**Legibility-target:** for-orchestrator-synthesis

- My own classifier over the author's saved rows gave 2,174 rows and `{'I': 1586, 'W': 126, 'O': 6}`. The doc's recipe over the live records gave `{'other': 6, 'installed': 1587, 'worktree': 126}`. The extra installed one is drift while the review runs.
- The first-name rule is sound for these records. No brief names both an installed and a worktree copy: the kinds per brief are I 1,532, W 110, I+O 55, O+W 16, O 5.
- All six "bare relative" briefs name `code-review` first. They look like briefs about that skill, not hand-overs of a critic file.
(paraphrased — no quote available because the evidence is private transcript records, reported as counts only.)

**Evidence:** `F/ind.log`, `F/recipe.log`, `F/o2.log` (commands `python3 ind.py`, `python3 recipe.py`, `python3 o2.py`; cwd `F`; exit 0)

---

## Claim 2: "The 126 match the write-guard study's count. They come from 13 transcripts, each a build loop. No transcript mixed the two"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number, session type and non-mixing of the transcripts; does not cover transcripts outside this container.
**Legibility-target:** for-orchestrator-synthesis

- Recomputed: 13 files hold worktree briefs. All 13 open with the build-loop prompt, and none holds an installed brief.
- The study says "126 recorded briefs in 30 days named a worktree's" (`docs/working/research-2026-12-23-write-guard-write-detection.md:298`).
(Counts paraphrased — no quote available because the source is private transcripts.)

**Evidence:** `F/ind.log`, `F/o.log`, `F/cause2.out`, `docs/working/research-2026-12-23-write-guard-write-detection.md:298`

---

## Claim 3: "Nine of the 13 had loaded `code-review` with the Skill tool, which told them its base directory … They still wrote the worktree's path"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers loading, order and the base directory shown; does not establish why each loop chose the worktree path.
**Legibility-target:** for-orchestrator-synthesis

In all nine, the Skill call comes before the first worktree brief. The author's script shows the base directory `/home/node/.claude/skills/code-review` in each. (paraphrased — no quote available because the source is private transcripts.)

**Evidence:** `F/ord.log` (`python3 ord.py`, cwd `F`, exit 0), `F/cause2.out`

---

## Claim 4: "The other four never loaded the skill and read the checkout's `skills/code-review/SKILL.md` as a file … Of the ten … that did not load the skill, four …; of the 141 that did, nine"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 4/10 and 9/141 splits and the presence of file reads; does not establish that each of the four read the file in full.
**Legibility-target:** for-orchestrator-synthesis

- The loop table sums to 141 skill-loaded (9 worktree) and 10 not loaded (4 worktree).
- All four made Read, `sed -n` or `cat` calls on the worktree's file before their first brief. One used only `sed -n` and `wc`.
(paraphrased — no quote available because the source is private transcripts.)

**Evidence:** `F/cause2.out`, `F/o.log`, `F/ord.log`

---

## Claim 5: "Most loops got it right under the same text, 132 of those 141"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:21`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the 141 loops named and which text they were shown; does not establish that agents followed the file named.
**Legibility-target:** for-author

- "Same text" holds. All 141 loaded a copy with both the "this session loaded" wording and the "inside claude-workflows" offer.
- The 132 is 141 minus 9, so it means "not a worktree copy". Only 131 named an installed file first. The other loop's only such brief named a bare relative `code-review` path.
- Precise version: "131 of those 141 named the installed copy; one named only a bare relative path."
(paraphrased — no quote available because the source is private transcripts.)

**Evidence:** `F/ord.log`, `F/o.log`

---

## Claim 6: The introducing line offered "the repo's `skills/` inside claude-workflows"; the dispatch steps asked for "the file this session loaded" and gave the installed path "only as an example"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:25-26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old wording in both skills; does not establish that the wording caused the choice, which the doc itself marks [inferred].
**Legibility-target:** for-orchestrator-synthesis

- The removed lines read "`~/.claude/skills/` when installed, the repo's `skills/` inside claude-workflows" (`main:skills/code-review/SKILL.md:14`).
- They also read "the absolute path of the `code-fact-check` skill file this session loaded (e.g. `$HOME/.claude/skills/code-fact-check/SKILL.md` when installed" (`main:skills/code-review/SKILL.md`, Stage 1 step 1). `draft-review` has the same pair.

**Evidence:** `skills/code-review/SKILL.md:14`, `skills/code-review/SKILL.md:481-483`, `skills/draft-review/SKILL.md:14`, `skills/draft-review/SKILL.md:185-187`

---

## Claim 7a: "The build loop's prompt tells it to start every command in its worktree"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the current prompt text; does not establish its effect on loops.
**Legibility-target:** for-orchestrator-synthesis

The prompt says `start every command with "cd $DIR &&"` (`scripts/build-loop.sh:2474`; excerpt ends inside the heredoc; enclosing `loop_prompt()` continues past `:2494` — read).

**Evidence:** `scripts/build-loop.sh:2470-2495`

---

## Claim 7b: "The prompt names no skill file, so it is not the source by itself"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:27`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which skill paths the prompt names; does not establish which copy of `rubric.md` loops opened.
**Legibility-target:** for-author

- It names no `SKILL.md`. It does name one of the skill's own reference files by a relative repo path: `"Fact-check runs:" line (skills/code-review/references/rubric.md)` (`scripts/build-loop.sh:2478`; the heredoc continues — read).
- From the loop's worktree, that path resolves to the branch's copy. The new rule says such files come from the installed copy ("open your own the same way", `skills/code-review/SKILL.md:46`).
- Precise version: "names no `SKILL.md`, though it names `references/rubric.md` by a relative path." The brief puts `build-loop.sh` out of scope and asks that needed changes be named in the doc. The doc does not name this one.

**Evidence:** `scripts/build-loop.sh:2478`, `skills/code-review/SKILL.md:45-46`

---

## Claim 8: "Of the 12 branches …, two changed the `code-review` skill (`fact-check-report-names` and `critic-report-names`, both `SKILL.md` and `references/rubric.md`), and no merge found changed a fact-check or critic skill file"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every file touched by any commit in the 12 final merges; does not establish whether a branch's base differed from the installed release, a limit the doc states.
**Legibility-target:** for-orchestrator-synthesis

- All 12 branches have a build-loop merge on main. One brief name accounts for two of the 13 loops.
- Merges `9e746c8fb` and `411fa72c1` each touch `skills/code-review/SKILL.md` and `skills/code-review/references/rubric.md`.
- The only other `skills/` file in the 12 final merges is `skills/dev-cycle/SKILL.md`, in `8a9f9a840` and `e4977f855`. It is not a reviewer file.
(paraphrased — no quote available because this is a git file listing over 12 merges.)

**Evidence:** `F/br.log` (`bash F/br.sh`, cwd the worktree; the script prints everything and exits 1 only because its last `[ -n "$br" ]` test is false)

---

## Claim 9: "Of 1,565 agents given an installed skill file, 11 opened the checkout's `patterns/orchestrated-review.md` with the Read tool"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Read-tool calls only; does not cover reads through Bash, nor whether the file was read as instructions (the doc says this was not checked).
**Legibility-target:** for-orchestrator-synthesis

- Re-run: 1,566 agents (drift of one) and 11 reads.
- The same output also has 61 agents that opened a checkout `SKILL.md`, and 4 agent-and-file reads of checkout `references/` files. The doc does not mention them. They may be reviewed material.
(paraphrased — no quote available because the source is private transcripts.)

**Evidence:** `F/follow.out` (`python3 follow.py`, cwd `S`; exit code not separately captured, output complete)

---

## Claim 10: "`~/.claude/skills` is a link to `/opt/claude-workflows/skills`, which is root-owned; `../../patterns/` resolves there too"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:39`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container's link target, its ownership and path resolution; does not establish that the link itself is protected (it is owned by `node`).
**Legibility-target:** for-orchestrator-synthesis

- `ls -ld` shows `/home/node/.claude/skills -> /opt/claude-workflows/skills`, and the target as `dr-xr-xr-x … root root`.
- `../../patterns/orchestrated-review.md` is readable from both installed skills. It also resolves when a tool collapses `..` first, because `~/.claude/patterns` is linked too.
(paraphrased — no quote available because the claim is about directory layout.)

**Evidence:** `/home/node/.claude/skills`, `/opt/claude-workflows/patterns/orchestrated-review.md` (`ls -ld` and `test -r`, run about 23:32 -0800; output seen in session, not saved to a file)

---

## Claim 11: "The rubric's first lines and tables keep their grammar (`scripts/lib/rubric-check.sh`). The new fallback line goes under the Scope line, not among the first lines"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:44`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers parsing of the worked-example rubric with one sample fallback line added; does not establish the result for a fallback line that itself begins "Fact-check runs:".
**Legibility-target:** for-orchestrator-synthesis

- `rubric_parse` gives identical records with and without the line: 1 red, 3 amber, `runs ok 1, 3`.
- The skill says "the rubric (one line under its `**Scope:**` line)" (`skills/code-review/SKILL.md:50`). The template's Scope line comes after the heading (`skills/code-review/references/rubric.md:69`).

**Evidence:** `F/rub-fb.md` (`rubric_parse` on that file and on `test/skills/code-review/rubric-current-format.md`; output seen in session, not saved), `skills/code-review/references/rubric.md:18-69`

---

## Claim 12: "Decision 022 records the same fault in the retired Gate 1h … The fix read the installed copy and warned when it fell back to the branch's"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what decision 022 says, and so RD:61's "also Gate 1h's old behaviour"; does not re-test the gate or separately confirm that it is retired.
**Legibility-target:** for-orchestrator-synthesis

"Gate 1h, where the reviewer was pointed at the skill file inside the branch under review. Gate 1h now reads `/opt/claude-workflows/skills/code-review/SKILL.md` instead, and warns loudly when it has to fall back to the branch copy." (`docs/decisions/022-claude-workflows-payload-in-cc-isolated.md:66-68`)

**Evidence:** `docs/decisions/022-claude-workflows-payload-in-cc-isolated.md:62-68`

---

## Claim 13: "`code-review` Step 3.5 already runs the installed override-log script, \"never the reviewed branch's own copy\""

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:49`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and the rule it cites; does not establish that loops obey it.
**Legibility-target:** for-author

The substance is right, but the words in quotation marks are not the source's. It reads "never the reviewed branch's own `scripts/` copy, which that branch could change" (`skills/code-review/SKILL.md:190`; excerpt ends inside Step 3.5's paragraph — read). The quote drops "`scripts/`" with no ellipsis.

**Evidence:** `skills/code-review/SKILL.md:190`

---

## Claim 14: "Hard constraints: H2 (a gap is named, never silent)" and the table's "H2: yes" for the chosen fallback

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:53-59`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers how the doc's gloss compares with H2's text; does not decide whether H2 governs a review skill's fallback.
**Legibility-target:** for-author

- H2 says more than "named". It reads: "A gate or boundary fails closed and loudly: a missing dependency … or degraded primitive refuses and names what went unenforced" (`docs/constraints.md:6`; the entry continues — read).
- The chosen option names the gap but goes on with a file the branch may have edited, so it meets the "loudly" half and not the "refuses" half.
- The brief uses the same short gloss ("H2 (a gap is named)") and asks that hosts without the skills keep working, so the choice follows the brief.
- Precise version: say that H2 also asks a gate to refuse, and that the brief's criterion 3 is why the run continues.

**Evidence:** `docs/constraints.md:6`, `docs/working/briefs/2026-12-23-review-briefs-installed-skills.md` (criterion 3)

---

## Claim 15: The "uses that mean the working copy on purpose" table (generate-reports.bash, 23 runners, self-eval, a review of a changed skill, bats suites)

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:70-76`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which copy each use reads; does not run the report generator or `/self-eval`.
**Legibility-target:** for-orchestrator-synthesis

- Generator: `SKILL_FILE="$SCRIPT_DIR/../../skills/${SKILL}/SKILL.md"`, then `claude_args+=(--system-prompt-file "$SKILL_FILE")` for the default arm (`test/skills/generate-reports.bash`; whole file read). It refuses a skill with no runner, so it cannot load the two changed skills.
- Runners: there are 23, none for `code-review` or `draft-review`. One has `PERSONAS_CATALOG="$REPO_ROOT/skills/ai-personas-critique/personas.md"` (`test/skills/ai-personas-critique/runner.bash:9`). `self-eval`'s copies fixture skills from `test/skills/self-eval/base/skills/` (`runner.bash:23`), not the live ones.
- Self-eval: "Given a name without a path, look in `skills/` first, then `workflows/`" (`skills/self-eval/SKILL.md`, Step 1).
- Changed skill under review: "its copy is then what the agent reviews, not what it follows" (`skills/code-review/SKILL.md:44-45`).
- Bats: the only suite directly in `test/skills/` that mentions `.claude/skills` is the changed one, as expected text (paraphrased — no quote available because this is an absence of grep hits).

**Evidence:** `test/skills/generate-reports.bash`, `test/skills/ai-personas-critique/runner.bash:9`, `test/skills/self-eval/runner.bash:23`, `skills/self-eval/SKILL.md:28-37`

---

## Claim 16: "No other text sends a reviewer to a checkout's skill file, so nothing outside the two skills was changed"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:80`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers text telling a dispatched reviewer which skill file to follow in `skills/`, `workflows/`, `patterns/`, `guides/` and `scripts/`; does not cover text that steers the loop itself to a checkout's skill or reference files, which exists.
**Legibility-target:** for-orchestrator-synthesis

- My own greps found no other such text. The one other explicit pointer uses the installed path: "defined by `~/.claude/skills/test-strategy/SKILL.md`" (`workflows/research-plan-implement.md:283`).
- Loop-steering text the doc's list omits:
  - `scripts/build-loop.sh:2478` (Claim 7b).
  - Relative links such as `../skills/code-review/SKILL.md#step-1-determine-scope` (`workflows/pr-prep.md:159`). They lead to the checkout's skill when a loop follows the repo's own `pr-prep.md`, which the doc's item 1 says the routers allow.
(The absence of other hits is paraphrased — no quote available because it is an absence of grep results.)

**Evidence:** `workflows/research-plan-implement.md:283`, `workflows/pr-prep.md:159`, `scripts/build-loop.sh:2478`

---

## Claim 17: The three "listed only" items: the routers' wording, the pr-prep lite-check "is the same file", and "nine of the 151 loops"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:82-84`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two quotes and the 9/151 count; does not establish how often a loop followed a branch-edited workflow.
**Legibility-target:** for-orchestrator-synthesis

- Router: "the installed copy at `~/.claude/workflows/pr-prep.md`, or this repo's own file when working inside claude-workflows" (`skills/pr-prep/SKILL.md:19-21`). Nine router skills carry this wording.
- Lite check: "(In claude-workflows itself, `scripts/lite-review.py` is the same file.)" (`workflows/pr-prep.md:233`).
- Count: 141 + 10 = 151 loops. Of the 10 that did not load the skill, 9 read a checkout copy as a file (5 with installed briefs, 4 with worktree briefs).
- The loop prompt does say "a run of the code-review skill (/code-review)" (`scripts/build-loop.sh:2478`; the heredoc continues — read).

**Evidence:** `skills/pr-prep/SKILL.md:19-21`, `skills/divergent-design/SKILL.md:42-44`, `workflows/pr-prep.md:233`, `F/cause2.out`

---

## Claim 18: "FP-066, FP-067: Both are about repo skills that were not registered in a session"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:88-89`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries' text; does not re-check the commit they cite.
**Legibility-target:** for-orchestrator-synthesis

"symptom:repo-skills-never-registered-in-any-container-session" and "symptom:builtin-name-collision-disguises-missing-skill" (`docs/failure-patterns.md:209-210`).

**Evidence:** `docs/failure-patterns.md:209-210`

---

## Claim 19: "Pin it in `test/skills/subagent-context-delivery.bats` (four cases). With the old skill text put back, all four fail"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers full reverts and 28 single mutations run in a copy; does not establish that every changed phrase is pinned (8 mutations survive, listed below).
**Legibility-target:** for-orchestrator-synthesis

With both old files, or either one alone, tests 5, 6, 7 and 8 (the four new cases) all fail. At HEAD all pass. One part at a time, for each skill:

| Part reverted or removed | Tests that fail |
|---|---|
| Introducing line | 7 |
| Each of the two dispatch steps | 7, 8 |
| `code-review` Stage 2.5 wording | 8 |
| Reminder | 8 |
| Whole rule section | 5, 6 |
| Fallback paragraph, or only "never quietly" | 6 |
| Linked-files clause, or the "never the copy" clause | 5 |

So each case can fail on its own part. Four edits survive in each skill (8 in all):
- "exists in neither copy" put back to "doesn't exist".
- The three places to report the fallback (plan summary, rubric, chat synthesis).
- Which fallback file comes first (beside the loaded skill, else the checkout's). Test 6 is titled "names the file used when there is no installed copy", but it does not pin which file.
- "tell each agent to open them relative to its skill file".

(paraphrased — no quote available because these are test results.)

**Evidence:** `F/mut.log` (`python3 mut.py`, cwd `F`, exit 0), `test/skills/subagent-context-delivery.bats:62-122`

---

## Claim 20a: "Run this in the container; it prints counts only. Before the change: 1,586 installed, 126 worktree, 6 other"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the embedded recipe run as written, and its labels for the path shapes in today's records; does not establish correct labels for path shapes not yet seen (below).
**Legibility-target:** for-orchestrator-synthesis

- It runs, exits 0, and prints only counts: 1,587 / 126 / 6 and 13 transcripts.
- On synthetic briefs it labels `~`, `$HOME`, `/home/node` and `/opt` paths installed, and `.worktrees/` paths worktree.
- Three shapes would be mislabelled or missed. None occurs in today's records:
  - A copy under `.claude/worktrees/<name>/skills/` counts as `other`.
  - `.worktrees/<name>/.claude/skills/` counts as `installed`.
  - A brief that names the reviewed skill by a relative path before handing over a worktree file counts as `other`.
- `other` also merges bare relative paths with a main checkout's `/workspace/skills/`.
(paraphrased — no quote available because these are run results.)

**Evidence:** `F/recipe.log` (`python3 recipe.py`, cwd `F`, exit 0), `F/recipe.py`, `F/o2.log`; synthetic inputs in `F/syn/`

---

## Claim 20b: "Read it so: any worktree count from a session started after the release is a miss. Open that transcript …"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:146`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers whether the recipe's output supports these reading steps; does not dispute that a worktree count after the release is a miss.
**Legibility-target:** for-author

- The output shows neither which transcript nor when its session started. The recipe collects the paths in `where`, then prints only `len(where)` (`RD`, last line of the Python block).
- It selects files by modification time (`os.path.getmtime(f) < time.time() - DAYS * 86400`; the loop continues — read). A session started before the release but still being written counts in full, even with `DAYS` set to the days since the release.
- The "It worked if loops that loaded the skill …" test needs the loaded or not-loaded split, which the recipe does not compute either.
- Precise version: print the paths in `where` (and each session's first timestamp), or tell the reader to add that.

**Evidence:** `F/recipe.log`, `F/recipe.py`

---

## Claim 21: The rule's links and paths: "`references/`, `../../patterns/`" and "`personas.md`, `../../patterns/`" come from the installed copy; steps link `#which-copy-an-agent-follows`

**Location:** `skills/code-review/SKILL.md:39-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers sampled linked files and the rule's in-page links in both skills; does not check every anchor inside the linked files.
**Legibility-target:** for-orchestrator-synthesis

- Each skill has one heading `### Which copy an agent follows` and three links to `#which-copy-an-agent-follows`. All six match the heading's anchor.
- Readable under `~/.claude/skills`: `code-review/references/rubric.md`, `ai-personas-critique/personas.md`, and `../../patterns/orchestrated-review.md` from both skills.
- The installed copies of both `SKILL.md` files are identical to main's today.
(paraphrased — no quote available because the claim is about link targets and directory layout.)

**Evidence:** `skills/code-review/SKILL.md:39`, `skills/draft-review/SKILL.md:32`, `/home/node/.claude/skills/code-review/references/rubric.md` (`test -r`, `diff -q`, `grep`, about 23:32 -0800; output seen in session, not saved)

---

## Claim 22: The new rule fits the other instructions in both skills (missing-skill rule, paste rule, rubric template)

**Location:** `skills/code-review/SKILL.md:41-52`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the missing-skill rule, paste rule, dispatch steps, reminders and rubric header; does not establish that a no-skills host's rubric will carry the line, since the template does not show it.
**Legibility-target:** for-orchestrator-synthesis

- Missing skill: "If a listed skill's `SKILL.md` exists in neither copy, skip it and note the gap" (`skills/code-review/SKILL.md:204`). This agrees with the fallback, which applies when a non-installed copy exists. `draft-review` Step 1 matches (`skills/draft-review/SKILL.md:91`).
- Paste: "only when the agent cannot reach the path" stays (`skills/code-review/SKILL.md:487`, `:911-912`; `skills/draft-review/SKILL.md:190-191`). It concerns delivery, not which copy.
- Rubric: the parser is unaffected (Claim 11). `skills/code-review/references/rubric.md` says "Use this exact format" and does not mention the optional fallback line, so only `SKILL.md` carries that instruction. This is a gap in cross-reference, not a contradiction. The doc gives a reason only for having no line on a normal run (`RD:85`).

**Evidence:** `skills/code-review/SKILL.md:204`, `skills/code-review/SKILL.md:481-487`, `skills/code-review/SKILL.md:909-912`, `skills/code-review/SKILL.md:1065-1066`, `skills/draft-review/SKILL.md:91`, `skills/draft-review/SKILL.md:185-192`, `skills/draft-review/SKILL.md:250-257`

---

## Claim 23: Test comments: "Nine build loops whose session had loaded the installed code-review skill still briefed their reviewers with the reviewed worktree's skill files; the wording allowed both copies" and "Two dispatch steps per skill (fact-check, critics), each linking the rule"

**Location:** `test/skills/subagent-context-delivery.bats:63-64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both comments and the suite passing at HEAD; does not cover dispatch steps added later, which the count of 2 would not notice unless they match the same pattern.
**Legibility-target:** for-orchestrator-synthesis

- The nine loops are Claim 3. The two linked dispatch steps in each skill are at `skills/code-review/SKILL.md:481-483` and `:909-911`, and `skills/draft-review/SKILL.md:185-187` and `:250-252`.
- `code-review`'s third hand-over (Stage 2.5) says "installed" without a link, and the test checks it separately.
- The changed suite and two related ones gave 43 ok, 0 not ok.
(paraphrased — no quote available because this combines test results and several call sites.)

**Evidence:** `F/bats.log` (`bats test/skills/subagent-context-delivery.bats test/skills/code-review-context-delivery.bats test/skills/code-review-format-contract.bats`, cwd the worktree, exit 0), `test/skills/subagent-context-delivery.bats:113`

---

## Claim 24: Commit message: "In the last 30 days 13 build loops handed over the reviewed worktree's copy (126 briefs), nine of them after loading the installed skill. Both skills now state one rule …"

**Location:** commit `325e6608` message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the "after loading" order and the summary of the rule; does not establish that future loops will obey it.
**Legibility-target:** for-orchestrator-synthesis

- The counts and order are Claims 1 to 3.
- The rule text matches: "Every agent follows the **installed** skill file" (`skills/code-review/SKILL.md:41`; the section runs to `:52` — read), linked files at `:45-46`, and the fallback at `:48-52`.
- The skills ask for the "could have edited it" note only when the file is in the repo under review. The message leaves out that condition, with no loss of meaning.

**Evidence:** `F/ord.log`, `F/ind.log`, `skills/code-review/SKILL.md:41-52`, `skills/draft-review/SKILL.md:34-44`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 5** (`RD:21`): "132 of those 141" got it right is really "not a worktree copy". 131 named the installed file; one named only a bare relative path.
- **Claim 7b** (`RD:27`): the loop prompt names no `SKILL.md`, but it does name `skills/code-review/references/rubric.md` by relative path (`scripts/build-loop.sh:2478`). In a worktree that is the branch's copy. Say so, and list it for the dev cycle.
- **Claim 13** (`RD:49`): the quotation drops a word. The source says "own `scripts/` copy".
- **Claim 14** (`RD:53`): H2 also says a gate "refuses", not only that a gap is named. State that the brief's criterion 3 is why the run continues.
- **Claim 20b** (`RD:146`): the recipe prints neither the transcript paths nor session start times that the reading steps need. It already holds the paths in `where`.

### Unverifiable
- None.

No fabricated symbol or API was found, so there is nothing to add to `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a full code fact-check report, structured per the code-fact-check skill, returned as your final message.
- Answered: yes. Every item on the "particularly need checking" list has a verdict.
- Out of scope: code quality and design judgement; whether future loops obey the rule; whether each branch's base differed from the installed release (the doc states that limit); the full test suite and `scripts/confine-tests.sh`, which I did not run.
- Escalate: `scripts/build-loop.sh:2478` still points loops at a relative `skills/code-review/references/rubric.md`, which the brief bars this branch from editing (Claim 7b). Four parts of the new wording in each skill can be reverted or removed without failing a test (Claim 19); weigh that against the brief's criterion 6.
