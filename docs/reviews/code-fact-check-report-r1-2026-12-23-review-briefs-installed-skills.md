Commit: 2ba463f6

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-review-briefs-installed-skills (claude-workflows)
**Scope:** full branch vs main (main...HEAD), without docs/reviews/; claims in the research doc, skill text, test comments and commits 325e6608, 8235ea29, 9b3ee059
**Checked:** 2026-12-24
**Total claims checked:** 20
**Summary:** 20 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

**Short names used below**
- RD = `docs/working/research-2026-12-23-review-briefs-installed-skills.md`
- S = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/f3-r1`

**Executed runs** (times are -08:00)

| Run | Command | cwd | Exit | When | Output |
|---|---|---|---|---|---|
| E1 | `python3 count.py`, then `cause2.py`, then `follow.py` (copies) | S/count | 0, 0, 0 | 12-23 23:59:21 to 23:59:59 | S/count/count.out, cause2.out, follow.out |
| E2 | `python3 recipe.py` (the program extracted from RD's fenced block) | S/recipe | 0 | about 12-23 23:59 | S/recipe/recipe.out |
| E3 | `bats test/skills/subagent-context-delivery.bats test/skills/code-review-context-delivery.bats` (HEAD copy) | S/t | 0 | 12-24 00:00:16 | S/bats-head.out |
| E4 | `bats test/skills/subagent-context-delivery.bats` (HEAD copy with main's `skills/`) | S/old | 1, as expected | just after E3 | S/bats-old.out |
| E5 | `python3 m.py` (the author's mutation script, copied) | S/t | 0 | 12-24 00:01:06 to 00:01:43 | S/mut.out |
| E6 | `rubric_parse` on this branch's rubric, without and with a `Skill file:` line | working copy (read only) | 0 | about 12-24 00:02 | S/a.out, S/b.out |

E1 and E2 read transcripts that are still growing, so their counts are true only as of the time shown.

Three further ad hoc checks (`mix.py`, `order.py` in S/count, and an inline date check) printed to the terminal. Their output was not captured to a file. Where used below, they support a verdict that also rests on E1.

---

## Claim 1: "2,174 dispatches" and "Installed 1,586 / A worktree's own 126 / A bare relative path 6"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:10-17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the totals and the first-named-file classification; does not establish that the first-named file is the one each agent actually followed (the doc states this as its assumption).

E1 now prints `agent dispatches 2187` and `{'installed': 1599, 'worktree': 126, 'relative': 6}`. The +13 on both the total and the installed count is drift from dispatches made since the doc was written. The 126 and 6 are unchanged. The earliest dated dispatch is 2026-11-24, so "last 30 days" holds; 7 rows carry no date.

**Evidence:** S/count/count.out

---

## Claim 2: "They come from 13 transcripts, each a build loop. No transcript mixed the two"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers mixing of installed and worktree copies; does not cover the one loop that mixed installed (6) with a bare relative path (1).

- `cause2.out` lists 13 worktree rows, all in its `'loop'` class (4 + 4 + 5).
- Per transcript, the mix is installed 139, worktree 13, relative 3, installed+relative 1.
- All 126 briefs name the loop's own worktree.
- The match with the write-guard study holds: its item 3 says "126 recorded briefs in 30 days named a worktree's" (`docs/working/research-2026-12-23-write-guard-write-detection.md:298`).

**Evidence:** S/count/cause2.out, `docs/working/research-2026-12-23-write-guard-write-detection.md:298`

---

## Claim 3: "Nine of the 13 had loaded `code-review` with the Skill tool … The other four never loaded the skill"; "four of ten"; "131 … nine … one" of 141; "nine of the 151 loops"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:19-21`, and search item 5
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the counts and the order of load and dispatch; does not establish why a loop chose the path (the doc marks that [inferred]).

- **Not loaded:** 1 + 5 + 4 = 10 loops, of which 4 named a worktree. Nine of the ten read the checkout's file, which gives the "nine of 151".
- **Loaded:** 66 + 67 + 4 + 5 = 142 now, against 141 in the doc. Nine named a worktree and one loop named only a relative path.
- **Order:** in all nine, the Skill call precedes the first worktree dispatch, so "just loaded" and the commit's "after loading" hold.
- **Base directory:** it was `/home/node/.claude/skills/code-review` in all nine.
- **The other four:** all four read the checkout's `code-review/SKILL.md`.

**Evidence:** S/count/cause2.out

---

## Claim 4: the three points of "Likeliest cause" (old wording; "e.g. … when installed"; the loop prompt)

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:23-29`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers the quotations and what the prompt says; does not establish causation.

- Main's `skills/code-review/SKILL.md:14` has "the repo's `skills/` inside claude-workflows". Lines 466 and 894 have "skill file this session loaded" and "skill file as this session loaded it".
- Main's `skills/draft-review/SKILL.md:14`, `:171` and `:235` match in the same way.
- `scripts/build-loop.sh:2474` says `start every command with "cd $DIR &&"`.
- `scripts/build-loop.sh:2478` names `skills/code-review/references/rubric.md`.
- The prompt names no `SKILL.md` (paraphrased — no quote available because the claim covers absence: grep found no hit in the script).

**Evidence:** `scripts/build-loop.sh:2474-2478`

---

## Claim 5: "Of the 12 branches …, two changed the `code-review` skill …, and no merge found changed a fact-check or critic skill file"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers the 12 landing merges on main, found by name; does not cover intermediate branch states or bases newer than the release (the doc says so).

`git diff --name-only <merge>^1 <merge> -- skills` for each landing merge gives:
- `9e746c8fb` and `411fa72c1`: `skills/code-review/SKILL.md` and `skills/code-review/references/rubric.md`.
- `8a9f9a840` and `e4977f855`: only `skills/dev-cycle/SKILL.md`.
- The other eight: nothing.

The 13 loops map to 12 branch names; `dev-cycle-one-decision-entries` appears twice.

**Evidence:** merges 9e746c8fb, 411fa72c1, 8a9f9a840, e4977f855; S/count/cause2.out

---

## Claim 6: "Of 1,565 agents given an installed skill file, 11 opened the checkout's `patterns/orchestrated-review.md` … 61 opened a checkout's `SKILL.md` and 4 a file under its `references/`"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers opens with the Read tool only; does not cover files opened through Bash, or whether they served as instructions.

E1 now prints 1578 agents, 11 and 61, plus 2 + 1 + 1 = 4 under `references/`. The +13 agents is drift.

**Evidence:** S/count/follow.out

---

## Claim 7: "the installed copy has no `docs/`"; "`~/.claude/skills` is a link to `/opt/claude-workflows/skills`, which is root-owned; `../../patterns/` resolves there too"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:33`, `:39`; commit 9b3ee059
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers this container's payload; does not cover other hosts, or the link itself, which the session user owns.

Directory listing (paraphrased — no quote available because the claim is about directory layout):
- `skills`, `patterns`, `guides` and `workflows` under `~/.claude` all link into `/opt/claude-workflows`, which is `root root` and read-only.
- `/opt/claude-workflows/docs` does not exist.
- `../../patterns/orchestrated-review.md` resolves to `/opt/claude-workflows/patterns/orchestrated-review.md`.

**Evidence:** `/opt/claude-workflows`, `/home/node/.claude`

---

## Claim 8: Prior art (decision 022; Step 3.5) and "the shape of Gate 1h's old fallback, which also fell back to the branch's copy and said so, but had no order and no skip"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:48-49`, `:61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers Gate 1h's selection of the `code-review` skill file; does not cover how it resolved each critic's file beyond the added directory.

- Decision 022 says Gate 1h "now reads `/opt/claude-workflows/skills/code-review/SKILL.md` instead, and warns loudly when it has to fall back to the branch copy" (`docs/decisions/022-claude-workflows-payload-in-cc-isolated.md:67-68`).
- The retired script (parent of 9c392ac16, `scripts/self-improvement.sh:1588-1592`) has one fallback, `CR_SKILL="skills/code-review/SKILL.md"`. It prints "falling back to the branch copy (untrusted)" and has no other option and no skip.
- Step 3.5 says to use "the installed copy … never the reviewed branch's own `scripts/` copy" (`skills/code-review/SKILL.md:195`).

**Evidence:** `docs/decisions/022-claude-workflows-payload-in-cc-isolated.md:65-68`, `skills/code-review/SKILL.md:195`

---

## Claim 9: the design table and its reading of H1, H2, S3 and criterion 3

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:51-61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers agreement with the constraint texts and the brief, and that every reviewer skill has an installed copy today; does not establish that this is so by construction, since a critic added to main would have none until the next release.

- **H1:** "runs from a copy that change cannot edit" (`docs/constraints.md`).
- **H2:** "refuses and names what went unenforced".
- **S3:** "Reuse the existing reviewed mechanism … before adding a second".
- **Criterion 3:** "Neither H2 (a gap is named) nor use on a host without the installed skills is broken".
- **"every skill has an installed copy":** `diff -rq` of the installed and branch `skills/` reports three differing files and none present on one side only. The reviewer skills whose add dates I checked all predate the July 2026 payload.

**Evidence:** `docs/constraints.md`, `docs/working/briefs/2026-12-23-review-briefs-installed-skills.md`

---

## Claim 10: the residual-risk sentences, ending "In each case the rubric says so; no script reads that line"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:61`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers what the rule tells the orchestrator to write and the absence of a reader; does not establish that an orchestrator will write it, since nothing enforces the line.

- The fallback order in `skills/code-review/SKILL.md:50-57` ends at "in claude-workflows only, the checkout's", so each named case can occur.
- The line must end `; the branch could have edited it` when "the path is in the repo under review".
- No script or hook reads the line (paraphrased — no quote available because the claim covers absence: a case-insensitive grep for "skill file:" in `scripts` and `hooks` has no hit).

**Evidence:** `skills/code-review/SKILL.md:50-57`

---

## Claim 11: "four of the five dispatch steps link it, and the fifth (code-review Stage 2.5, submitted claims) says "installed" and follows Stage 1's steps"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers the five known steps; does not cover any dispatch step added later. The fifth gets the own-files clause only by reference to Stage 1.

- The links are at `skills/code-review/SKILL.md:489` and `:919`, and `skills/draft-review/SKILL.md:194` and `:261`.
- The fifth, at `skills/code-review/SKILL.md:1076-1077`, reads "same mechanics as a Stage-1 replicate: give it the installed `code-fact-check` skill file by path".

**Evidence:** `skills/code-review/SKILL.md:487-495`, `:917-925`, `:1076-1077`; `skills/draft-review/SKILL.md:192-198`, `:259-265`

---

## Claim 12: the "Uses that mean the working copy on purpose" table

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:68-76`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers the file references and the count of 23; does not establish that a live report generation works, since none was run.

- `SKILL_FILE="$SCRIPT_DIR/../../skills/${SKILL}/SKILL.md"` (`test/skills/generate-reports.bash:146`) is passed by `--system-prompt-file "$SKILL_FILE"` (`:272`).
- There are 23 runner files, none for the two changed skills. Neither skill's name occurs in the runners or in `generate-reports.bash`.
- `PERSONAS_CATALOG="$REPO_ROOT/skills/ai-personas-critique/personas.md"` (`test/skills/ai-personas-critique/runner.bash:9`).
- `/self-eval`: "look in `skills/` first, then `workflows/`" (`skills/self-eval/SKILL.md`, Step 1).

**Evidence:** `test/skills/generate-reports.bash:146`, `:272`; `test/skills/ai-personas-critique/runner.bash:9`

---

## Claim 13: the search section, "No other text sends a reviewer to a checkout's skill file", and its five items

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:78-88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium (the absence rests on grep patterns)
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers the quotations, and a grep of the five folders for skill-file, installed-copy and session-loaded wording; does not rule out differently worded text.

- **Item 1:** the routers read "the installed copy at `~/.claude/workflows/pr-prep.md`, or this repo's own file when working inside" (`skills/pr-prep/SKILL.md:19-20`).
- **Item 2:** "`scripts/lite-review.py` is the same file" (`workflows/pr-prep.md:233`).
- **Item 3:** the line "Each review pass of that loop" is `scripts/build-loop.sh:2478`.
- **Item 4:** `chat-synthesis.md` has no `Skill file:` text (grep, no hit).
- **Item 5:** the prompt says each pass "is a run of the code-review skill (/code-review)" (`scripts/build-loop.sh:2478`).

**Evidence:** `skills/pr-prep/SKILL.md:19-20`, `workflows/pr-prep.md:233`, `scripts/build-loop.sh:2478`

---

## Claim 14: "With the old skill text put back, all five fail, and 27 single changes of the new wording (13 in code-review, 14 in draft-review) each fail at least one"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the author's 27 mutations and main's `skills/`; does not establish that every possible rewording is caught.

- E3: all 22 cases pass at HEAD.
- E4: cases 1-4 pass and cases 5-9 (the five new ones) fail.
- E5: 13 + 14 mutations, each with at least one `not ok`; it ends `survived 0`.

**Evidence:** S/bats-head.out, S/bats-old.out, S/mut.out

---

## Claim 15: the count recipe and the reading steps under it

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:110-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers running it as written today and each reading step; does not establish that the transcript format will still match the "loaded" regex in a month.

- E2 prints `{'other': 6, 'installed': 1599, 'worktree': 126} transcripts naming a worktree's copy: 13`, then 13 lines with start time, flag and path.
- The flag reads 9 "loaded" and 4 "not loaded", the same totals as the independent JSON parse in E1.
- The file filter is `os.path.getmtime(f) < time.time() - DAYS * 86400`, which supports "picks files by when they last changed".
- `other` is whatever is neither installed nor under `.worktrees/`, as described.
- The printed start times are the transcripts' UTC stamps.

**Evidence:** S/recipe/recipe.out

---

## Claim 16: the rule's own-files list and paths: "(`references/`, `personas.md`, `patterns/`, `guides/`, `workflows/`) … come from the same copy as its skill file: the installed ones, under `$HOME/.claude/`. The `docs/` files a skill names are the project's"

**Location:** `skills/code-review/SKILL.md:45-48`, `skills/draft-review/SKILL.md:38-41`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers the reviewer skills both orchestrators dispatch, except the three business-plan critics, whose named files were not listed; does not establish that every `docs/` path exists in another project (`code-fact-check` cites claude-workflows' own `docs/working/fn-trace-skill-levers-2026-08-21.md` as evidence, which other projects lack).

I extracted the paths named in 16 installed skill files (paraphrased — no quote available because the claim spans 16 files):
- Their own files fall only in the five listed kinds. Examples are `guides/skill-recovery.md`, `../../patterns/orchestrated-review.md`, `../../workflows/divergent-design.md` and `workflows/research-plan-implement.md`.
- The folders those names point to exist in the installed tree, `patterns/orchestrated-review.md`, `personas.md`, `skill-recovery.md` and the named workflow files among them.

**Evidence:** `/opt/claude-workflows/skills`, `skills/code-review/SKILL.md:45-48`

---

## Claim 17: links to `#which-copy-an-agent-follows` resolve, and the rule agrees with the other instructions in the same skill

**Location:** `skills/code-review/SKILL.md:39-57`, `skills/draft-review/SKILL.md:32-50`, `skills/code-review/references/rubric.md:61-64`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the anchors, the missing-skill rule, dispatch, paste, plan step, rubric placement and the gate's parser; does not cover `chat-synthesis.md`, which has no slot for the line (listed as search item 4).

- **Anchors:** each skill has exactly one `### Which copy an agent follows` heading (pinned by a case that passes in E3). `../SKILL.md#…` from `references/` points to it.
- **Missing skill:** "finds no file for a listed skill, skip it and note the gap" agrees with "skip that skill and name the gap".
- **Clause given to agents:** "come from that same copy" fits both the installed and the fallback case.
- **Placement:** the line goes "directly under the template's `**Scope:**` line, above any Carried forward table" (`rubric.md:61-64`). Line 250 still says the table goes "directly under the status line, before `## 🔴 Must Fix`". The new sentence settles the order.
- **Parser:** E6 gives identical records with and without the line.

**Evidence:** `skills/code-review/SKILL.md:39-57`, `:209`; `skills/code-review/references/rubric.md:61-64`, `:247-252`; S/a.out, S/b.out

---

## Claim 18: the test file's comments ("Nine build loops whose session had loaded the installed code-review skill still briefed …"; "on one line, so that wrapping cannot split a phrase"; "Two dispatch steps per skill (fact-check, critics), each linking the rule")

**Location:** `test/skills/subagent-context-delivery.bats:62-64`, `:68`, `:134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the three comments; "two dispatch steps" means the two that link the rule, not code-review's total of three (the third has its own assertion at the end of the same case).

- The nine loops are Claim 3.
- `copy_rule` ends in `tr -s '[:space:]' ' '`, which joins the section onto one line.
- The `-eq 2` assertions pass for both skills in E3.

**Evidence:** `test/skills/subagent-context-delivery.bats:62-73`, `:132-144`; S/bats-head.out

---

## Claim 19: commit messages 325e6608 and 8235ea29

**Location:** commits 325e6608, 8235ea29
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers each message against its own commit's text; does not carry over to HEAD, where later commits replaced some wording.

- **325e6608:** its counts are Claims 1-3. Its rule text has "The files a skill links to … come from the installed copy too", and a fallback that names the file and says "that the branch could have edited it".
- **8235ea29:** its text has "in claude-workflows only, the checkout's. If none does, skip that skill and name the gap", covers files a skill "links to or names" including `guides/`, and gives the line one fixed form. That commit also adds the mention to `rubric.md` and to draft-review's format.

**Evidence:** `git show 325e6608`, `git show 8235ea29`

---

## Claim 20: commit message 9b3ee059

**Location:** commit 9b3ee059
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers what the message says changed; does not establish that any agent actually missed the hallucination log (the message says "could").

- The old clause was "files the skill links to or names come from the installed copy too", with no bound, and the installed tree has no `docs/`.
- The new clause lists the five kinds, adds `workflows/`, and says "`docs/` files are the project's".
- The fallback now has "Its own files then come from that same copy, and its line covers them".
- draft-review's chat format gained the `Skill file:` bullet (`skills/draft-review/SKILL.md:387`).
- The research-doc diff holds the four named corrections: quotation, Gate 1h comparison, residual risk and dispatch-step count.

**Evidence:** `git show 9b3ee059`, `skills/draft-review/SKILL.md:387`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
None.

Two residues are recorded in Scope fields; neither changes a verdict:
- **Claim 9:** "every skill has an installed copy" is true today, not by construction.
- **Claim 16:** some `docs/` paths a skill cites are claude-workflows' own evidence docs, absent in other projects.

## Goal-Alignment Note

- **Success criterion:** a full code fact-check report, structured per the code-fact-check skill, returned as your final message.
- **Answered:** yes. Every item in the claims brief was checked, and the counts, the recipe, the pins and the 27 mutations were rerun in my scratch copy.
- **Out of scope:** docs/reviews/ files and their commits (175b3e74, 2ba463f6); the full test run already in progress; whether orchestrators obey the wording in practice.
- **Escalate:** nothing blocking. The brief still reads `Status: open`; its criterion 11 asks for that to change in the merge.
