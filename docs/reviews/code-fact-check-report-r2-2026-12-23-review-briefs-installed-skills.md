Commit: 175b3e74

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-review-briefs-installed-skills (claude-workflows)
**Scope:** branch fix/review-briefs-installed-skills, `main...HEAD`, without docs/reviews/ files
**Checked:** 2026-12-23 (container clock 2026-12-24T07:47Z to 07:51Z)
**Total claims checked:** 20
**Summary:** 17 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Abbreviations:
- **RD** = `docs/working/research-2026-12-23-review-briefs-installed-skills.md`
- **CR** = `skills/code-review/SKILL.md`
- **DR** = `skills/draft-review/SKILL.md`
- **FC** = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/fc-r2` (captured outputs)

No claim matches a pattern in the part of `docs/reviews/hallucination-patterns.md` I read. I read its first 6,000 bytes, not all of it. No fabrication was found, so there is nothing to add to that log.

---

## Claim 1: "2,174 dispatches … 1,586 / 126 / 6 … They come from 13 transcripts, each a build loop. No transcript mixed the two"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:10-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts under the stated rule (first reviewer skill file a brief names, in files modified in the last 30 days); does not establish that every such brief handed that file over as instructions.
**Legibility-target:** for-orchestrator-synthesis

- The saved `rows.json` reproduces the figures exactly: 2,174 dispatches; installed 1,586, worktree 126, relative 6.
- A fresh scan gives 2,181 and 1,593 / 126 / 6. That is 7 more, all installed, which is expected drift.
- The 13 worktree transcripts (9 + 4) all open as build loops. None pairs worktree with installed.
- The write-guard study gives the same number: "126 recorded briefs in 30 days named a worktree's" (`docs/working/research-2026-12-23-write-guard-write-detection.md`, "For the dev cycle", item 3).

(paraphrased — no quote available because the evidence is aggregate script output over private transcripts)

Provenance, cwd `FC/cnt`:
- `python3 count.py`, exit 0, 07:47:35Z
- `python3 split.py` in `FC/cnt/orig`, exit 0, 07:48:51Z

**Evidence:** `FC/cnt/count.out`, `FC/cnt/orig/split.out`

---

## Claim 2: "Nine of the 13 had loaded `code-review` … The other four never loaded the skill and read the checkout's … Of the ten … four …; of the 141 … nine … 131 … one only a bare relative path"; "nine of the 151 loops"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:19-21`, `:86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers build loops that dispatched at least one brief naming a reviewer skill file; does not establish why a loop chose a copy, nor count loops whose reviewers were given no skill path.
**Legibility-target:** for-orchestrator-synthesis

- **Loaded loops, 141:** 130 named only installed, 1 installed first and also relative (so 131), 9 worktree, 1 relative.
- **Not loaded, 10:** 5 installed, 1 relative, 4 worktree.
- All nine loaded worktree loops were told the base directory `/home/node/.claude/skills/code-review`.
- The four others read the checkout file with Read, `cat` or `sed -n`.
- Nine of the ten non-loading loops touched the checkout's file. The tenth never did.
- A run on current data shows 142 loaded loops, which is drift.

(paraphrased — no quote available because the evidence is aggregate script output over private transcripts)

Provenance, cwd `FC/cnt`:
- `python3 cause2.py`, exit 0, 07:47:43Z
- `python3 split.py` in `orig/`, exit 0, 07:48:51Z
- `python3 five.py`, exit 0, 07:50:55Z

**Evidence:** `FC/cnt/cause2.out`, `FC/cnt/orig/split.out`, `FC/cnt/five.out`

---

## Claim 3: The three likeliest-cause items (old introducing line; "the file this session loaded" with the installed path only as an example; the loop prompt)

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:23-29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the old texts and the loop prompt say; does not establish causation, which the doc itself marks [inferred].
**Legibility-target:** for-orchestrator-synthesis

- The removed line on main read "the repo's `skills/` inside claude-workflows".
- The removed step read "skill file this session loaded (e.g. `$HOME/.claude/skills/code-fact-check/SKILL.md` when installed".
- `scripts/build-loop.sh:2474` says `start every command with "cd $DIR &&"`.
- `scripts/build-loop.sh:2478` names `(skills/code-review/references/rubric.md)`.
- The script holds no `SKILL.md` (paraphrased — no quote available because this is an absence of grep hits).

**Evidence:** `scripts/build-loop.sh:2470-2497`, `git diff main...HEAD -- skills/`

---

## Claim 4: "Of the 12 branches (two of the 13 loops served one branch), two changed the `code-review` skill … and no merge found changed a fact-check or critic skill file"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each branch's merge into main; does not establish whether a branch's base was newer than the installed release (the doc says so), nor edits made and reverted inside a branch.
**Legibility-target:** for-orchestrator-synthesis

- `dev-cycle-one-decision-entries` appears for two loops, which gives 12 branches. All 12 merges were found.
- `9e746c8fb` (fact-check-report-names) and `411fa72c1` (critic-report-names) each changed `skills/code-review/SKILL.md` and `skills/code-review/references/rubric.md`.
- Two others (`8a9f9a840`, `e4977f855`) changed only `skills/dev-cycle/SKILL.md` under `skills/` and `patterns/`. The other eight changed nothing there.

(paraphrased — no quote available because the evidence is 12 file lists)

Provenance: `git log main --merges --grep=<slug>`, then `git diff --name-only M^1...M^2 -- skills patterns` for each branch. The cwd was the working copy, about 07:48Z. The loop completed normally. No output file was captured, so rerun it to audit.

**Evidence:** merges `9e746c8fb`, `411fa72c1`, `8a9f9a840`, `e4977f855`

---

## Claim 5: "Of 1,565 agents given an installed skill file, 11 opened the checkout's `patterns/orchestrated-review.md` with the Read tool"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Read calls on that one pattern file; does not cover Bash reads, or the few Read calls on other linked files in a checkout (`references/rubric` 2, `override-log` 1, `reader-brief` 1), which the doc does not mention.
**Legibility-target:** for-orchestrator-synthesis

The rerun gives 1,572 agents and 11. The 7 extra agents match the drift in Claim 1 (paraphrased — no quote available because the evidence is aggregate script output).

Provenance: `python3 follow.py`, cwd `FC/cnt`, exit 0, 07:48:44Z.

**Evidence:** `FC/cnt/follow.out`

---

## Claim 6: "What exists": where each skill hands over a skill file; `~/.claude/skills` is a root-owned link; `../../patterns/` resolves there

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:37-39`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this container's install and the listed places in the two skills; does not establish the layout on a bare host.
**Legibility-target:** for-orchestrator-synthesis

- `skills -> /opt/claude-workflows/skills`, whose directory is `dr-xr-xr-x 1 root root` (directory listing).
- Both `/home/node/.claude/patterns/orchestrated-review.md` and `/opt/claude-workflows/patterns/orchestrated-review.md` exist.
- The listed places match CR lines 14, 485, 913, 1071 and 1375, and DR lines 14, 190, 256 and 592.

**Evidence:** `skills/code-review/SKILL.md:14`, `:485`, `:913`, `:1071`, `:1375`; `skills/draft-review/SKILL.md:14`, `:190`, `:256`, `:592`

---

## Claim 7: "Agents still read their skill file by path…"; "The rubric's first lines and tables keep their grammar … The new fallback line goes under the Scope line"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:43-44`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `rubric_parse` on this branch's rubric with the line added under Scope, and the three named suites; does not cover a rubric that also has a Carried forward table.
**Legibility-target:** for-orchestrator-synthesis

- Adding a `Skill file: … not installed; the branch could have edited it` line under `**Scope:**` left the `rubric_parse` output byte-identical (`same`, `runs ok 1`).
- `code-review-context-delivery.bats` passed 13 of 13, and `code-review-format-contract.bats` 22 of 22.

(paraphrased — no quote available because the evidence is test output)

Provenance:
- `bash rc.sh FC/repo`, cwd `FC`, exit 0, 07:51:00Z
- `bats test/skills/code-review-context-delivery.bats`, cwd `FC/repo`, exit 0, 07:49:46Z
- `bats test/skills/code-review-format-contract.bats`, cwd `FC/repo`, exit 0, 07:49:49Z

**Evidence:** `FC/rc.out`, `FC/code-review-context-delivery.tap`, `FC/code-review-format-contract.tap`, `FC/new.tap`

---

## Claim 8: Prior art: decision 022 and the retired Gate 1h; Step 3.5 runs the installed override-log script

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:48-49`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what record 022, the last version of the gate and Step 3.5 say; does not establish that the gate's fallback ever ran.
**Legibility-target:** for-orchestrator-synthesis

- Record 022: "the reviewer was pointed at the skill file inside the branch under review. Gate 1h now reads `/opt/claude-workflows/skills/code-review/SKILL.md` instead, and warns loudly when it has to fall back to the branch copy."
- The gate's script was removed in `9c392ac16`, "retire and remove the self-improvement loop".
- `skills/code-review/SKILL.md:193` says "never the reviewed branch's own `scripts/` copy, which that branch could change".

**Evidence:** `docs/decisions/022-claude-workflows-payload-in-cc-isolated.md`, `skills/code-review/SKILL.md:193`

---

## Claim 9a: The design paragraph and table against H1, H2, S3 and criterion 3

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:53-61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrases of the constraints and the criterion, the table cells, and the match between the stated fallback order and the skills' text; does not endorse "dominates", which is a judgment (option 2 scores higher on H1 and H2).
**Legibility-target:** for-orchestrator-synthesis

- H1: "Code that gates, reviews or bounds a change runs from a copy that change cannot edit".
- H2: "refuses and names what went unenforced".
- S3: "Reuse the existing reviewed mechanism … before adding a second" (`docs/constraints.md`).
- Criterion 3: "It says which file it used and that the branch could have edited it."
- The stated order matches `skills/code-review/SKILL.md:49-51`: "the path the user or this session gives for that skill, the file beside the copy of this skill that this session loaded, and, in claude-workflows only, the checkout's."

**Evidence:** `docs/constraints.md`, `docs/working/briefs/2026-12-23-review-briefs-installed-skills.md`, `skills/code-review/SKILL.md:49-55`

---

## Claim 9b: "and it is Gate 1h's old behaviour"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:61`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate's fallback branch in its last version; does not cover the rest of that gate.
**Legibility-target:** for-author

Both go on with another copy and say so. Gate 1h had one fallback, though: the branch's copy, in any repo, announced by a console note.

```bash
# 9c392ac16^:scripts/self-improvement.sh:1588-1592
if [ ! -r "$CR_SKILL" ]; then
    CR_SKILL="skills/code-review/SKILL.md"
    CR_ADD_DIR=""
    echo "    NOTE: baked review skill not found; falling back to the branch copy (untrusted)."
fi
```

(excerpt ends :1592; the enclosing gate continues — only :1576-1593 was read)

The new rule tries two other sources first, uses the checkout only in claude-workflows, and otherwise skips the skill. Line 48's "has the same shape" is the precise wording.

**Evidence:** `git show 9c392ac16^:scripts/self-improvement.sh` lines 1576-1593, `skills/code-review/SKILL.md:49-55`

---

## Claim 9c: "Residual risk: in this repo, a branch that adds a new critic is reviewed by that critic as the branch wrote it, and the rubric says so"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:61`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which cases the rule's text sends to a branch's copy; does not establish how often a host lacks the install.
**Legibility-target:** for-author

The stated case is right but is not the only one. The rule's fallback also covers "skills not installed on this host" (`skills/code-review/SKILL.md:49`). In this repo every reviewer's file can then be the checkout's.

The second source, "the file beside the copy of this skill that this session loaded" (`:50-51`), has no limit on where that copy lives. It can be a file in the reviewed repo if the session loaded the skill from there. Both cases are disclosed by the `Skill file:` line.

Precise version: "with no installed copy, or for a critic the branch adds, reviewers may follow the branch's files, and the rubric says so".

**Evidence:** `skills/code-review/SKILL.md:49-55`, `skills/draft-review/SKILL.md:42-48`

---

## Claim 10: "every dispatch step links it" (RD); "the dispatch steps pass it on" (commit 8235ea29)

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:64`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all five dispatch steps that hand over a skill file in the two skills; does not establish what agents do in practice.
**Legibility-target:** for-author

Four of the five link the rule and pass on the linked-files clause: CR Stages 1 and 2, DR Stages 1 and 2. The fifth, code-review Stage 2.5 step 3, does neither in its own text:

> "same mechanics as a Stage-1 replicate: give it the installed `code-fact-check` skill file by path" (`skills/code-review/SKILL.md:1070-1071`; excerpt ends :1071; the step continues — read in the diff only as far as its opening lines)

It inherits both through "same mechanics as a Stage-1 replicate". Precise version: "every Stage 1 and Stage 2 dispatch step links it; Stage 2.5 inherits it from Stage 1".

**Evidence:** `skills/code-review/SKILL.md:485-492`, `:913-918`, `:1070-1071`; `skills/draft-review/SKILL.md:190-195`, `:256-260`

---

## Claim 11: The "Uses that mean the working copy on purpose" table

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:70-76`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium (the last row was checked by search, not by reading every suite)
**Verification mode:** static
**Scope:** Covers the named files' source paths; does not establish that a live report generation works (it needs a live `claude`).
**Legibility-target:** for-orchestrator-synthesis

- `test/skills/generate-reports.bash:146` has `SKILL_FILE="$SCRIPT_DIR/../../skills/${SKILL}/SKILL.md"`, and `:272` has `--system-prompt-file "$SKILL_FILE"`. It exits with "no runner for" a skill that has no runner.
- There are 23 `runner.bash` files. None is for, or mentions, `code-review` or `draft-review`.
- The personas runner uses `$REPO_ROOT/skills/ai-personas-critique/personas.md` (`:9`).
- `skills/self-eval/SKILL.md:31` takes a target by "File path: `skills/fact-check/SKILL.md`".
- Bats hits on `.claude/skills` are guard and gate payloads or temp fixtures, not reads of the installed copy (paraphrased — no quote available because it spans seven suites).

**Evidence:** `test/skills/generate-reports.bash:146-158`, `:272`; `test/skills/ai-personas-critique/runner.bash:9`; `skills/self-eval/SKILL.md:30-37`

---

## Claim 12: "No other text sends a reviewer to a checkout's skill file", and listed items 1 to 4

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:80-85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium (an absence claim, checked with two keyword searches)
**Verification mode:** static
**Scope:** Covers `skills/`, `workflows/`, `patterns/`, `guides/` and `scripts/`; does not cover text elsewhere, or a phrasing the searches miss. Item 5 is in Claim 2.
**Legibility-target:** for-orchestrator-synthesis

1. The routers say "the installed copy at `~/.claude/workflows/pr-prep.md`, or this repo's own file when working inside" claude-workflows (`skills/pr-prep/SKILL.md:19-20`). The same wording is in the other eight routers found.
2. `workflows/pr-prep.md:233`: "(In claude-workflows itself, `scripts/lite-review.py` is the same file.)"
3. `scripts/build-loop.sh:2478` starts "Each review pass of that loop" and names the relative rubric path.
4. `chat-synthesis.md` has no mention of the fallback line, while CR:52-53 asks for it in "the chat synthesis" (paraphrased — no quote available because this is an absence of grep hits).

**Evidence:** `skills/pr-prep/SKILL.md:19-20`, `workflows/pr-prep.md:233`, `scripts/build-loop.sh:2478`, `skills/code-review/references/chat-synthesis.md`

---

## Claim 13: "FP-066, FP-067 … Both are about repo skills that were not registered in a session … once false without anyone noticing"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:90-93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries and record 022's account; does not check the drafted FP entry's format against a gate.
**Legibility-target:** for-orchestrator-synthesis

- `docs/failure-patterns.md:209`: "symptom:repo-skills-never-registered-in-any-container-session".
- `docs/failure-patterns.md:210`: "symptom:builtin-name-collision-disguises-missing-skill".
- Record 022: "None of the repo's 25 skills were registered", and "Two things disguised this".

**Evidence:** `docs/failure-patterns.md:209-210`, `docs/decisions/022-claude-workflows-payload-in-cc-isolated.md`

---

## Claim 14: "(five cases). With the old skill text put back, all five fail, and nine single changes of the new wording in each skill each fail at least one"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the author's nine changes (`mut/m.py`) applied to each skill, and all of `skills/` taken from main; does not establish that any other weakening is caught. The dropped Stage 2.5 link of Claim 10 is one that is not.
**Legibility-target:** for-orchestrator-synthesis

- Branch text: 9 of 9 pass.
- `skills/` from main: cases 5 to 9 (the five new ones) fail and 1 to 4 pass.
- All 18 single changes fail at least one case.

(paraphrased — no quote available because the evidence is test output)

Provenance:
- `bats test/skills/subagent-context-delivery.bats`, cwd `FC/repo`, exit 0, 07:48:57Z
- The same command, cwd `FC/old`, exit 1, 07:48:59Z
- `python3 m.py`, cwd `FC/mut`, exit 0, 07:50:35Z

**Evidence:** `FC/new.tap`, `FC/old.tap`, `FC/mut.out`

---

## Claim 15: The count recipe, its stated output and its reading steps

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:111-155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the embedded script run as written on today's records; does not establish that records survive until the later count. `other` would also hold any path that is neither installed nor under `.worktrees/`, such as a scratch copy. The recipe does not print the 141 denominator.
**Legibility-target:** for-orchestrator-synthesis

- It prints `{'other': 6, 'installed': 1593, 'worktree': 126} transcripts naming a worktree's copy: 13`. Then come 13 lines, each with a start time, `loaded` or `not loaded`, and a path.
- The flag marks 9 loaded and 4 not loaded, the same 9 and 4 that `cause2.py` finds by parsing the JSON. The regex therefore works on these records.
- The start time and path support the "started after the release" and "open its rubric" steps.

(paraphrased — no quote available because the full output holds private transcript paths)

Provenance: `python3 recipe.py` (the heredoc body extracted unchanged), cwd `FC/cnt`, exit 0, 07:47:58Z. True as of the records at that time.

**Evidence:** `FC/cnt/recipe.out`

---

## Claim 16: The "Which copy an agent follows" rule: its paths, its links, and agreement with the rest of each skill

**Location:** `skills/code-review/SKILL.md:39-55`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same section in `skills/draft-review/SKILL.md:32-48`, the pointer in `skills/code-review/references/rubric.md:61-64`, and every `patterns/`, `guides/`, `references/` and `personas.md` file named by the 18 skills involved; does not cover other repo paths those skills name (such as `docs/working/…`), nor whether agents obey the rule.
**Legibility-target:** for-orchestrator-synthesis

- **Paths:** every named file exists under `/home/node/.claude/`. `personas.md` belongs to `ai-personas-critique` and exists beside its skill file.
- **Links:** `cross-reference-integrity.bats` passes. The heading appears once in each skill, and `../SKILL.md#which-copy-an-agent-follows` points at it.
- **Missing skill:** CR:207 and DR:95 defer to the rule and "skip it and note the gap", which matches "skip that skill and name the gap".
- **Plan step:** CR:276 and DR:128 list the line.
- **Paste rule:** still limited to an agent that "cannot reach the path" (CR:492, DR:196).
- **Rubric placement:** the rule says "directly under its `**Scope:**` line", and `rubric.md:62-63` adds "above any Carried forward table". `rubric.md:250` still says that table "goes directly under the status line", which is the same line as Scope. The explicit "above" settles the order, so there is no contradiction, but only `rubric.md:63` says so.

Provenance: `bats test/cross-reference-integrity.bats`, cwd `FC/repo`, exit 0, 07:50:39Z.

**Evidence:** `skills/code-review/SKILL.md:39-55`, `:207`, `:276`, `:492`; `skills/draft-review/SKILL.md:32-48`, `:95`, `:128`, `:196`; `skills/code-review/references/rubric.md:61-64`, `:247-250`; `FC/xref.tap`

---

## Claim 17: Test comments: "Nine build loops whose session had loaded …; the wording allowed both copies"; "Two dispatch steps per skill (fact-check, critics), each linking the rule"

**Location:** `test/skills/subagent-context-delivery.bats:63-72`, `:129-135`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comments and the two-per-skill count; does not cover code-review's Stage 2.5 dispatch, which the test checks separately, only for the word "installed".
**Legibility-target:** for-orchestrator-synthesis

The nine loops are confirmed in Claim 2 and the old wording in Claim 3. The test asserts `[ "$n" -eq 2 ]` for each skill and passes. Test 9 does not claim that the Stage 2.5 dispatch links the rule.

Provenance: as in Claim 14 (`FC/repo`, exit 0, 07:48:57Z).

**Evidence:** `test/skills/subagent-context-delivery.bats:129-140`, `FC/new.tap`

---

## Claim 18: Commit messages 325e6608, 8235ea29 and 175b3e74

**Location:** `325e6608`, `8235ea29`, `175b3e74` (commit messages)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts, the described changes and "0 red, 8 amber fixed"; "the dispatch steps pass it on" is judged in Claim 10, and I did not check that every green row is closed.
**Legibility-target:** for-orchestrator-synthesis

- **325e6608:** its figures (13 loops, 126 briefs, nine) match Claims 1 and 2. 8235ea29 later replaced its fallback wording.
- **8235ea29:** the skills now read "in claude-workflows only, the checkout's" and "skip that skill and name the gap" (`skills/code-review/SKILL.md:51-52`). "links to or names" is at `:45`. Both rubric formats mention the line (`skills/code-review/references/rubric.md:61-64`, `skills/draft-review/SKILL.md:470-471`).
- **175b3e74:** the rubric has "None." under Must Fix, rows A1 to A8 all `Fixed`, and `Fact-check runs: 1`.

**Evidence:** `skills/code-review/SKILL.md:45-55`, `skills/draft-review/SKILL.md:470-471`, `docs/reviews/code-review-rubric-2026-12-23-review-briefs-installed-skills.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 9b** (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:61`): "it is Gate 1h's old behaviour" should be "has the shape of". The gate fell back straight to the branch's copy, with no order and no skip.
- **Claim 9c** (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:61`): the residual risk names only a newly added critic. With no installed skills, every reviewer in this repo may follow the checkout's file.
- **Claim 10** (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:64`): "every dispatch step links it" is four of five. Code-review Stage 2.5 step 3 says "installed" but only inherits the link and the linked-files clause from Stage 1.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion (restated verbatim):** a full code fact-check report, structured per the code-fact-check skill, returned as your final message.
- **Answered:** every item in the claims brief: the counts, the embedded recipe, the 12 branches, the design table, the "uses" and search sections, the pins with old text and with single changes, the rule's paths, links and agreement with the rest of each skill, the test comments and the commit messages.
- **Out of scope:** the contents of docs/reviews/ files, apart from the rubric rows 175b3e74 cites; whether agents obey the new wording in practice; the full test suite, which is running elsewhere.
- **Escalate:** nothing blocking. The three Mostly accurate items are wording fixes in the research doc. If Stage 2.5 should link the rule itself, that is a one-line change to `skills/code-review/SKILL.md:1070-1071`, and no current test case would notice its absence.
