Commit: 175b3e74

# Code Fact-Check Report

**Commit:** 175b3e74
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-23-review-briefs-installed-skills
**Scope:** full branch, `main...HEAD`, and its commit messages
**Checked:** 2026-12-23
**Total claims checked:** 24
**Summary:** 19 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Merged from three replicates, most severe verdict wins. RD, CR, DR, T, FC and $OUT are each replicate's own abbreviations; see its report (`code-fact-check-report-r<N>-2026-12-23-review-briefs-installed-skills.md`).

---

## Claim 1: "2,174 dispatches"; "1,586 / 126 / 6"; "They come from 13 transcripts, each a build loop. No transcript mixed the two"

**Location:** `RD:10-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts by first-named skill file and the 13 transcripts; does not establish that the first-named file was always the instruction file (the doc states that assumption).

- A re-run gives 2,181 dispatches and 1,593 / 126 / 6. The +7 matches records growing since the doc was written.
- All 13 worktree transcripts are build loops, and none mixes a worktree path with another kind.
- The earliest dated dispatch is 2026-11-24, so none falls outside the 30 days. Seven records have no date.
- The write-guard study gives the same 126: "126 recorded briefs in 30 days named a worktree's" (`docs/working/research-2026-12-23-write-guard-write-detection.md:298`).

(Counts paraphrased — no quote available because transcript text must not be copied.)

**Evidence:** `python3 count.py` (23:47:26, exit 0) → `FC/count.out`; `python3 cause2.py` (23:47:43, exit 0) → `FC/cause2.out`; `python3 order.py` (23:49:01, exit 0) → `FC/order.out`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 3: the introducing line offered "the repo's `skills/` inside claude-workflows"; the loop prompt starts every command in the worktree, names no `SKILL.md`, but names `references/rubric.md` by a relative path

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:25-27`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted old text and the current loop prompt; does not establish that these texts caused the behaviour, or what the prompt said when each older loop ran.
**Legibility-target:** for-orchestrator-synthesis

The old line is in the diff's removed text: "`~/.claude/skills/` when installed, the repo's `skills/` inside claude-workflows". The prompt says "start every command with "cd $DIR &&"" (`scripts/build-loop.sh:2474`) and "(skills/code-review/references/rubric.md)" (`scripts/build-loop.sh:2478`). No `SKILL.md` appears in that script (paraphrased — no quote available because the claim covers absence of code; grep has no hit).

**Evidence:** `scripts/build-loop.sh:2470-2484`, `main:skills/code-review/SKILL.md:14`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 4: "The dispatch steps asked for "the file this session loaded""

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:26`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording inside the quotation marks; the meaning and the rest of the sentence (installed path given only as an "e.g.") hold.
**Legibility-target:** for-author

The phrase in quotation marks is in none of the four old steps. They read:
- "`code-fact-check` skill file this session loaded" (`main:skills/code-review/SKILL.md:466`)
- "its skill file as this session loaded it" (`main:skills/code-review/SKILL.md:894`)
- "`fact-check` skill file this session loaded" (`main:skills/draft-review/SKILL.md:171`)
- "that critic's skill file as this session loaded it" (`main:skills/draft-review/SKILL.md:235`)

Precise version: quote only "this session loaded", as the brief does, or drop the quotation marks. The same phrase at RD:20 is also in quotation marks.

**Evidence:** `main:skills/code-review/SKILL.md:466-468`, `main:skills/code-review/SKILL.md:894-895`, `main:skills/draft-review/SKILL.md:171-172`, `main:skills/draft-review/SKILL.md:235-236`
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r1: "This is minor."

---

## Claim 5: "Of the 12 branches (two of the 13 loops served one branch), two changed the `code-review` skill … and no merge found changed a fact-check or critic skill file"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 6: "Of 1,565 agents given an installed skill file, 11 opened the checkout's `patterns/orchestrated-review.md` with the Read tool"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Read-tool opens of that one file; does not cover shell reads or the other checkout files such agents opened.
**Legibility-target:** for-orchestrator-synthesis

The rerun gives 1,572 agents and 11. The same output shows checkout opens that RD does not mention: 61 of a `SKILL.md`, 2 of `references/rubric`, 1 of `references/override-log` and 1 of `references/reader-brief`. Whether those were instructions or reviewed material is also unknown.

**Evidence:** `$OUT/follow.out`. Command `python3 follow.py`, cwd `$OUT`, exit 0, 07:48 UTC, over `~/.claude/projects` as of then.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "other checkout files read that the doc does not mention" (61 agents a SKILL.md, 4 a references file)

---

## Claim 7: "What exists", "Invariants" and "Prior art"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:37-49`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed hand-over places, the link and its owner, the by-path/paste tests, the rubric reader's handling of the new line, decision 022 and Step 3.5; does not cover a badly formed or misplaced `Skill file:` line.
**Legibility-target:** for-orchestrator-synthesis

- **Install:** `~/.claude/skills` links to `/opt/claude-workflows/skills`, which is owned by root (paraphrased — no quote available because this is `ls -ld` output). `patterns/orchestrated-review.md` exists beside it.
- **Decision 022:** "Gate 1h now reads `/opt/claude-workflows/skills/code-review/SKILL.md` instead, and warns loudly when it has to fall back to the branch copy" (`docs/decisions/022-claude-workflows-payload-in-cc-isolated.md:67-68`). The script that held the gate, `scripts/self-improvement.sh`, is gone, so "retired" holds.
- **Step 3.5:** "never the reviewed branch's own `scripts/` copy" (`skills/code-review/SKILL.md:193`).
- **Rubric grammar:** a rubric with a `Skill file:` line under Scope and above a Carried forward table still parses. Both rows read as fixed, `runs ok 1, 3`, and there is no `bad` record.

**Evidence:** `$OUT/rubparse.txt` (command `bash -c 'source t/scripts/lib/rubric-check.sh; rubric_parse rub.md'`, cwd `$OUT`, exit 0, 07:51 UTC); `$OUT/new.txt`; `docs/decisions/022-claude-workflows-payload-in-cc-isolated.md:64-68`; `skills/code-review/SKILL.md:193`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 8: The design paragraph and table (H1, H2, S3, criterion 3), "it is Gate 1h's old behaviour", and the fallback order

**Location:** `RD:53-61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the cited texts and with the skills' fallback order; does not judge the choice. "Never supplies … by itself" does not cover a session that itself loaded `code-review` from a project's own folder, since the second fallback is the file beside that loaded copy.

- H1: "Code that gates, reviews or bounds a change runs from a copy that change cannot edit".
- H2: "refuses and names what went unenforced".
- S3: "Reuse the existing reviewed mechanism … before adding a second".
- Criterion 3: "the run does not quietly use the branch's file. It says which file it used and that the branch could have edited it."

The table's "only by disclosure" and "names the gap, does not refuse" state the departures from H1 and H2 correctly. The order matches `skills/code-review/SKILL.md:49-52`.

**Evidence:** `docs/constraints.md` (H1, H2, S3), `docs/working/briefs/2026-12-23-review-briefs-installed-skills.md` (criterion 3), `skills/code-review/SKILL.md:49-55`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not cover a session that itself loaded `code-review` from a project's own folder" · r2+r3: does not endorse "dominates"; option 2 scores higher on H1 and H2

---

## Claim 9: "and it is Gate 1h's old behaviour"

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
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** none

---

## Claim 10: "Residual risk: in this repo, a branch that adds a new critic is reviewed by that critic as the branch wrote it, and the rubric says so"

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
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 11: "one section in each skill's Dependencies block; every dispatch step links it"

**Location:** `RD:64`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers all five dispatch steps that hand over a skill file; does not establish that an orchestrator would miss the rule at the fifth.

The section is in each Dependencies block once, and four of the five steps link it (`skills/code-review/SKILL.md:487`, `:915`; `skills/draft-review/SKILL.md:192`, `:258`). Stage 2.5 step 3 does not:

```
3. **Dispatch one fact-check agent** — same mechanics as a Stage-1 replicate: give it
   the installed `code-fact-check` skill file by path, deliver the review material …
```
(`skills/code-review/SKILL.md:1070-1071`; excerpt ends inside step 3, which continues past :1082 — read to :1082)

It reaches the rule, and the linked-files clause, only through "same mechanics as a Stage-1 replicate". Precise version: "every dispatch step but Stage 2.5's, which defers to Stage 1's, links it".

**Evidence:** `skills/code-review/SKILL.md:485-492`, `skills/code-review/SKILL.md:913-918`, `skills/code-review/SKILL.md:1070-1082`, `skills/draft-review/SKILL.md:190-195`, `skills/draft-review/SKILL.md:256-260`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "no current test case would notice its absence"

---

## Claim 12: The "Uses that mean the working copy on purpose" table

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 13: the search result ("No other text sends a reviewer to a checkout's skill file") and its five listed items

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:80-86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five items' quotations and references and a repeat grep of the five folders; does not prove no differently worded text exists.
**Legibility-target:** for-orchestrator-synthesis

- **Item 1:** "the installed copy at `~/.claude/workflows/pr-prep.md`, or this repo's own file when working inside claude-workflows" (`skills/pr-prep/SKILL.md:19-21`).
- **Item 2:** "(In claude-workflows itself, `scripts/lite-review.py` is the same file.)" (`workflows/pr-prep.md:233`).
- **Item 3:** the line starts "Each review pass of that loop" (`scripts/build-loop.sh:2478`). `rubric.md` does hold "Status words" (`:224`) and "Unified Severity Mapping" (`:387`).
- **Item 4:** `chat-synthesis.md` has no mention (paraphrased — no quote available because the claim covers absence of text).
- **Item 5:** not loaded plus checkout read = 5 + 4 = 9 loops; 10 + 141 = 151.

**Evidence:** `skills/pr-prep/SKILL.md:19-22`, `skills/divergent-design/SKILL.md:42-43`, `workflows/pr-prep.md:233`, `scripts/build-loop.sh:2478`, `$OUT/cause2.out`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 14: "FP-066, FP-067 … Both are about repo skills that were not registered in a session … once false without anyone noticing"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 15: "With the old skill text put back, all five fail, and nine single changes of the new wording in each skill each fail at least one"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `skills/` from main under the branch's tests, and the author's nine edits per skill; does not establish that every possible weakening is caught.
**Legibility-target:** for-orchestrator-synthesis

- **Branch text:** 22 of 22 cases pass across both delivery suites.
- **Old `skills/`:** cases 5 to 9 fail and cases 1 to 4 pass.
- **Mutations:** all 18 (nine in each file) fail one or two cases.

**Evidence:**
- `$OUT/new.txt`: `bats test/skills/subagent-context-delivery.bats test/skills/code-review-context-delivery.bats`, cwd `$OUT/t`, exit 0, 07:48 UTC
- `$OUT/old.txt`: `bats test/skills/subagent-context-delivery.bats`, cwd `$OUT/o`, exit 1 as expected, 07:48 UTC
- `$OUT/mut.txt`: the author's `m.py`, cwd `$OUT/t`, exit 0, 07:50 UTC
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 16: The count recipe "prints the counts, then one line for each transcript …: when it started, whether it had loaded `code-review`, and its path", and the reading steps under it

**Location:** `RD:111-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the block extracted verbatim and run today; does not cover a later transcript format. The "141" baseline is not printed by the recipe, only the worktree side of it.

- It printed 1,593 installed, 126 worktree and 6 other, then 13 lines, each with a start time, a flag and a path.
- The flag's regex gave 9 "loaded" and 4 "not loaded", matching the separate structured parse in Claim 2.
- "The script picks files by when they last changed" matches `os.path.getmtime(f) < time.time() - DAYS * 86400`.
- The 6 "other" are all relative paths today. The code would also put main-checkout copies there, as the doc says.

**Evidence:** `bash recipe.sh` (23:48:05, exit 0) → `FC/recipe.out`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: the recipe does not print the 141 total

---

## Claim 17: The "Which copy an agent follows" rule: its paths, its links, and agreement with the rest of each skill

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 18: Dispatch clause: "files the skill links to or names come from the installed copy too"

**Location:** `skills/code-review/SKILL.md:491-492`, `skills/code-review/SKILL.md:917`, `skills/draft-review/SKILL.md:194-195`, `skills/draft-review/SKILL.md:260`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the clause as an agent would receive it, without the rule section; no run showed an agent misled by it.

The rule section limits the files with a list: "(`references/`, `personas.md`, `patterns/`, `guides/`)" (`skills/code-review/SKILL.md:45`). The dispatch clauses drop that limit. The skill handed over in Stage 1 also names project files, for example "read `docs/reviews/hallucination-patterns.md` if it exists" (installed `code-fact-check/SKILL.md:57`). There is no `docs/` in the installed copy (paraphrased — no quote available because the claim covers an absent directory). Read literally, the clause points such files at a place where they do not exist, so an agent could take the pattern log as absent. Precise version: "the skill's own files (`references/`, `personas.md`, `patterns/`, `guides/`) come from the installed copy too". The bats case at `test/skills/subagent-context-delivery.bats:136-137` pins the current phrase.

**Evidence:** `skills/code-review/SKILL.md:45-47`, `skills/code-review/SKILL.md:491-492`, `/home/node/.claude/skills/code-fact-check/SKILL.md:57`
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r3: "`workflows/` is named by `fact-check` and `tech-debt-triage`. It is installed, but the rule does not list it"; a cited `docs/working/` file has no installed copy

---

## Claim 19: the fallback rule agrees with the missing-skill rule, plan step, dispatch steps and paste rule in both skills

**Location:** `skills/code-review/SKILL.md:49-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers textual agreement within each skill; does not establish how an orchestrator behaves, nor a project that ships its own `code-review` skill, where "the file beside the copy… this session loaded" would be that project's.
**Legibility-target:** for-orchestrator-synthesis

- **Rule:** "If none does, skip that skill and name the gap".
- **Missing-skill step:** "finds no file for a listed skill, skip it and note the gap in your plan summary" (`skills/code-review/SKILL.md:207`; the same for a critic at `skills/draft-review/SKILL.md:95`).
- **Plan step:** "Any agent whose skill file is not the installed one" (`skills/code-review/SKILL.md:276`, `skills/draft-review/SKILL.md:128`).
- **Paste rule:** still "only when the agent cannot reach the path" (`skills/code-review/SKILL.md:492`).

**Evidence:** `skills/code-review/SKILL.md:39-55`, `:207`, `:276`, `:485-492`, `:913-918`; `skills/draft-review/SKILL.md:32-48`, `:95`, `:128`, `:190-198`, `:256-264`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: does not establish what happens when a required skill has no file at all

---

## Claim 20: the `Skill file:` line goes "directly under the template's `**Scope:**` line, above any Carried forward table" (and under draft-review's `**Draft:**` line)

**Location:** `skills/code-review/references/rubric.md:61-64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both anchor lines exist, that the order against the Carried forward table is settled, and that the rubric reader accepts it; does not cover `test/skills/code-review-format-contract.bats`.
**Legibility-target:** for-orchestrator-synthesis

The template's `**Scope:**` line is also the status line. The Carried forward section says it "goes directly under the status line" (`skills/code-review/references/rubric.md:250`), and the new text's "above any Carried forward table" settles the order. draft-review's template has a `**Draft:** [title] | …` line. The parse run is the one in Claim 7.

**Evidence:** `skills/code-review/references/rubric.md:61-64`, `skills/code-review/references/rubric.md:247-250`, `skills/draft-review/SKILL.md:470-476`, `$OUT/rubparse.txt` (command, cwd, exit code and time as in Claim 7)
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** none

---

## Claim 21: test comments: "Nine build loops whose session had loaded the installed code-review skill still briefed their reviewers with the reviewed worktree's skill files; the wording allowed both copies"; "Two dispatch steps per skill (fact-check, critics), each linking the rule"

**Location:** `test/skills/subagent-context-delivery.bats:63-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comments and that the checks count two steps per skill; Stage 2.5's dispatch is pinned separately, for "installed" only and not for a link.
**Legibility-target:** for-orchestrator-synthesis

The nine loops are confirmed in Claim 2, and the old wording in Claims 3 and 4. The last case asserts `[ "$n" -eq 2 ]` for each skill, then greps Stage 2.5 for "give it the installed `code-fact-check` skill file by path". All cases pass.

**Evidence:** `test/skills/subagent-context-delivery.bats:60-141`, `$OUT/cause2.out`, `$OUT/new.txt` (commands, cwd, exit codes and times as in Claims 2 and 13)
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 22: commit 325e6608: "13 build loops handed over the reviewed worktree's copy (126 briefs), nine of them after loading the installed skill… a run with no installed copy names the file it used and that the branch could have edited it"

**Location:** commit 325e6608
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and the rule text as of that commit; its fallback order was replaced by 8235ea29.
**Legibility-target:** for-orchestrator-synthesis

The counts match Claims 1 and 2. The commit's own text says to state "which file each such agent followed and, if it is in the repo under review, that the branch could have edited it".

**Evidence:** `325e6608:skills/code-review/SKILL.md:39-54`
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** none

---

## Claim 23: commit 8235ea29: the fallback no longer follows another project's `skills/`; files named without a link are covered; the dispatch steps pass it on; "one fixed form that both rubric formats mention"

**Location:** commit 8235ea29
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text at HEAD; "the dispatch steps" means the four Stage 1 and Stage 2 steps, with Stage 2.5 inheriting from Stage 1.
**Legibility-target:** for-orchestrator-synthesis

The rule reads "in claude-workflows only, the checkout's" and "links to or names (… `guides/`)". The fixed form is `Skill file: <name> from <path>, not installed`. Its note that RD lists what `chat-synthesis.md` and `build-loop.sh` still need matches RD search items 3 and 4.

**Evidence:** `skills/code-review/SKILL.md:45-55`, `skills/code-review/references/rubric.md:61-64`, `skills/draft-review/SKILL.md:470-471`
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** none

---

## Claim 24: commit 175b3e74: "all rows closed"; "0 red, 8 amber fixed; fact-check k=1 plus three critics, all on installed skill files"

**Location:** commit 175b3e74
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rubric rows and the recorded dispatches; does not judge whether each fix is adequate.
**Legibility-target:** for-orchestrator-synthesis

The rubric has no red rows, A1 to A8 read "Fixed", and C1 to C8 read Fixed or Acknowledged, with `Fact-check runs: 1`. The recorded briefs for pass 1 are one `code-fact-check`, one `security-reviewer`, one `performance-reviewer` and one `api-consistency-reviewer`, all under `/home/node/.claude/` (paraphrased — no quote available because transcript text is not to be copied).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-review-briefs-installed-skills.md`, `$OUT/rows.json` (from the `count.py` run in Claim 1)
**Replicate verdicts:** r1=— · r2=Verified (compound) · r3=Verified
**Replicate annotations:** none

---

## Claims Requiring Attention

- **Claim 4**: "the file this session loaded" is in quotation marks but is not the old text (research doc :20, :26).
- **Claim 9**: "it is Gate 1h's old behaviour" should be "has the shape of" (:61).
- **Claim 10**: the residual risk names only a newly added critic; with no installed skills, every reviewer here may follow the checkout's file (:61).
- **Claim 11**: four of five dispatch steps link the rule; code-review Stage 2.5 step 3 (`skills/code-review/SKILL.md:1070`) does not (:64).
- **Claim 18**: the dispatch clause "files the skill links to or names" drops the rule's list, so read literally it sends project files such as `docs/reviews/hallucination-patterns.md` to an installed copy that does not exist (`skills/code-review/SKILL.md:491` and three more steps).

## Escalations

- `skills/code-review/SKILL.md:491` and three more steps: decide on the clause of claim 18 before merge (r1) — orchestrator; critics may weigh it.
- `skills/code-review/SKILL.md:1070`: whether Stage 2.5 should link the rule itself (r2) — orchestrator.
- `skills/code-review/SKILL.md:45`: the rule's list omits `workflows/` (r3) — orchestrator.

## Verdict stability

24 clusters. Reporting replicates agreed on 21, with 1 of those reported by a single replicate (claim 10). Disagreed on 3: claim 4 (r1 and r3 Mostly accurate, r2 Verified), claim 9 (r2 Mostly accurate, others Verified) and claim 18 (r1 Mostly accurate, others Verified). Agreement rate: 21/24, 87.5%.
