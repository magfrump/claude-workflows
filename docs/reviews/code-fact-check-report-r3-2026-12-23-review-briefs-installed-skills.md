Commit: 2ba463f6

# Code Fact-Check Report

**Repository:** /workspace (worktree wt-2026-12-23-review-briefs-installed-skills)
**Scope:** `main...HEAD` at 2ba463f6: research doc, two review skills, `references/rubric.md`, the bats file, commit messages. `docs/reviews/` files used as records only.
**Checked:** 2026-12-23 (runs at 2026-12-24T07:59Z to 08:02Z)
**Total claims checked:** 23
**Summary:** 22 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Shorthand:
- `RD` = `docs/working/research-2026-12-23-review-briefs-installed-skills.md`
- `CR` = `skills/code-review/SKILL.md`
- `DR` = `skills/draft-review/SKILL.md`
- `BATS` = `test/skills/subagent-context-delivery.bats`
- `S` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/f3-r3` (captured outputs)

No claim matches a logged hallucination pattern (I read the log with each entry cut to about 250 characters). No claim is a fabrication, so there is nothing to add to that log.

---

## Claim 1: "2,174 dispatches"; "1,586 | 126 | 6"

**Location:** `RD:10-16`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, classed by the first skill file named; does not establish that the first-named file was the one the agent followed.

A rerun gave `agent dispatches 2187` and `{'installed': 1599, 'worktree': 126, 'relative': 6}`. Both totals rose by the same 13, which fits this review's own agents. All dated rows fall within the window (earliest 2026-11-24); 7 rows have no timestamp. No brief names a business-plan critic, so leaving those three skills out of the pattern changes nothing.

Command: `python3 count.py`, cwd `S`, 2026-12-24T07:59Z. It was piped to `head`, so its own exit code was not captured; it wrote the full `rows.json`, which later scripts read.
**Evidence:** `S/rows.json`, `S/recipe.out` (same three counts)

---

## Claim 2: "13 transcripts, each a build loop. No transcript mixed the two"

**Location:** `RD:18`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers installed against worktree copies; does not say a loop never also used a relative path (one mixed installed and relative).

- By transcript, first-named kinds are `installed` 139, `worktree` 13, `relative` 3, `installed+relative` 1. None is installed plus worktree.
- No single brief names both an installed and a worktree path either.
- All 13 worktree rows are classed `loop`.

Commands: `python3 cause2.py > cause2.out` (exit 0) and `python3 extra.py` (exit code not separately recorded), cwd `S`, 2026-12-24T07:59Z and 08:00Z.
**Evidence:** `S/cause2.out`, `S/extra.py`

---

## Claim 3: "Nine of the 13 had loaded `code-review`"; "Of the ten … four …; of the 141 that did, nine"; "131 … nine … one"

**Location:** `RD:19-21`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the recorded base directory; does not establish why a loop chose its path.

- **Loaded the skill:** 142 loops now (66+67 without a worktree copy, 4+5 with one). That is the 141 plus one more installed loop. One names only a relative path.
- **Did not load it:** 1+5+4 = 10, and the four with a worktree copy all read the checkout's file.
- **Base directory:** all nine loaded rows show `/home/node/.claude/skills/code-review`.

Command: as claim 2.
**Evidence:** `S/cause2.out`

---

## Claim 4: The old wording offered both copies, and the loop prompt puts the worktree path in front (three listed causes)

**Location:** `RD:25-27`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted texts; does not establish causation, which the doc marks [inferred].

- `main:skills/code-review/SKILL.md:14`: "the repo's `skills/` inside claude-workflows". `:466-467`: "skill file this session loaded (e.g. … when installed". `:894-895` has the same shape for critics.
- `scripts/build-loop.sh:2474`: `start every command with "cd $DIR &&"`.
- `scripts/build-loop.sh:2478` names `skills/code-review/references/rubric.md` by a relative path.
- The script never says `SKILL.md` (paraphrased — no quote available because the claim covers absence: no grep hits).

**Evidence:** `scripts/build-loop.sh:2474-2481`

---

## Claim 5: "Of the 12 branches … two … changed the `code-review` skill …, and no merge found changed a fact-check or critic skill file"

**Location:** `RD:31`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers files changed by each branch's merge into main; does not establish that a branch's base matched the installed release, which the doc says itself.

All 12 names have a merge. Under `skills/`, `9e746c8fb` and `411fa72c1` changed `skills/code-review/SKILL.md` and `references/rubric.md`. `8a9f9a840` and `e4977f855` changed only `skills/dev-cycle/SKILL.md`. The rest changed nothing there (paraphrased — no quote available because it summarises `git diff --name-only` over 12 merges).

**Evidence:** `9e746c8fb`, `411fa72c1`, `8a9f9a840`, `e4977f855`

---

## Claim 6: "Of 1,565 agents given an installed skill file, 11 opened the checkout's `patterns/orchestrated-review.md` … 61 … `SKILL.md` and 4 a file under its `references/`"

**Location:** `RD:33`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Read-tool opens only; does not cover Bash reads, or whether a file was followed or reviewed.

The rerun gave 1,578 agents (again +13), 11, 61, and 2+1+1 = 4.

Command: `python3 follow.py`, cwd `S`, 2026-12-24T07:59Z. It printed its full table; its exit code was not separately recorded.
**Evidence:** `S/follow.py`

---

## Claim 7: The installed tree is root-owned, resolves `../../patterns/`, holds every skill, and has no `docs/`

**Location:** `RD:33`, `RD:39`, `RD:61`; `CR:45-47`
**Type:** Configuration
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container; does not cover other hosts, or the user-owned symlinks under `~/.claude`.

- `~/.claude/{skills,patterns,guides,workflows,scripts}` link into `/opt/claude-workflows`, whose entries are `root root` and read-only.
- `~/.claude/docs` does not exist, and `/opt/claude-workflows` lists no `docs`.
- A recursive diff of installed `skills/` against the branch shows no file on one side only. It shows just the three files this branch edits.

Command: `bash S/paths.sh`, 2026-12-24T07:59:17Z. Exit 1, which is the final `diff` reporting differences. Its output was printed, not saved; rerun the script to see it.
**Evidence:** `S/paths.sh`

---

## Claim 8: The rule's folder list covers the own files the reviewer skills name

**Location:** `CR:45-47`, `DR:38-40`
**Type:** Invariant
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers files named by the fact-check and critic skills both orchestrators can dispatch; does not cover `code-review`'s own `scripts/` reference, which the list omits.

- Named own files are `guides/skill-recovery.md` (all), `patterns/orchestrated-review.md` (several), `workflows/…` (fact-check, tech-debt-triage), `references/…` (ui-visual-review) and `personas.md` (ai-personas-critique). Everything else is under `docs/` (paraphrased — no quote available because it summarises a grep over 17 files).
- The omitted `scripts/` case has its own rule at `CR:195`: "never the reviewed branch's own `scripts/` copy".

**Evidence:** `CR:195`, `S/paths.sh`

---

## Claim 9: Decision 022 and Gate 1h: "had the same fault", "fell back to the branch's copy and said so, but had no order and no skip"

**Location:** `RD:48`, `RD:61`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill-source block of the removed script; does not cover the rest of Gate 1h.

- `docs/decisions/022-claude-workflows-payload-in-cc-isolated.md:66-68`: "the reviewer was pointed at the skill file inside the branch under review … warns loudly when it has to fall back to the branch copy".
- At `9c392ac16^`, `scripts/self-improvement.sh:1579` sets the `/opt` path and `:1589` falls back to `CR_SKILL="skills/code-review/SKILL.md"`. `:1591` prints "falling back to the branch copy (untrusted)". (Excerpt; the block was read through grep hits, not in full.)
- "Retired" is right: `9c392ac16` removed the script on 2026-12-06.

**Evidence:** `docs/decisions/022-claude-workflows-payload-in-cc-isolated.md:60-68`

---

## Claim 10: "`code-review` Step 3.5 already runs the installed override-log script"

**Location:** `RD:49`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the instruction text; does not establish that every run obeys it.

`CR:195`: "get the candidates from the installed copy, `python3 ~/.claude/scripts/override-log-prefilter.py` … never the reviewed branch's own `scripts/` copy".

**Evidence:** `CR:193-203`

---

## Claim 11: Design table and its H1, H2, S3 and criterion 3 paraphrases

**Location:** `RD:53-61`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers fidelity to the constraint and brief texts; does not judge whether the choice is right.

- **H1:** "runs from a copy that change cannot edit".
- **H2:** "refuses and names what went unenforced". The doc admits the chosen option "does not refuse".
- **S3:** "Reuse the existing reviewed mechanism … before adding a second".
- **Criterion 3:** "It says which file it used … Neither H2 (a gap is named) nor use on a host without the installed skills is broken."

**Evidence:** `docs/constraints.md`, `docs/working/briefs/2026-12-23-review-briefs-installed-skills.md`

---

## Claim 12a: "a branch that adds a new critic is reviewed by that critic as the branch wrote it"

**Location:** `RD:61`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers when a newly added critic is dispatched at all; does not dispute the residual risk once it is.

The risk is real but conditional. A new critic is not in the installed orchestrator's list, and `CR:209` says: "The orchestrator uses a fixed taxonomy of skills. Do not scan `skills/*.md` at runtime … If the user references a skill not listed here, they can include it via `--include`." So by default the new critic does not run.

Precise version: "a new critic, if it is included in the review, is followed as the branch wrote it".

**Evidence:** `CR:209`, `CR:48-57`

---

## Claim 12b: The other residual-risk sentences, including "no script reads that line"

**Location:** `RD:61`
**Type:** Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fallback order and the absence of a reader; does not establish that an orchestrator will write the line.

- `CR:48-51` puts "the file beside the copy of this skill that this session loaded" before "in claude-workflows only, the checkout's". Both can therefore be in the reviewed repo.
- `CR:56` ends the line with "the branch could have edited it" in that case.
- `Skill file:` has no hits in `scripts/` or `hooks/` (paraphrased — no quote available because the claim covers absence).

**Evidence:** `CR:48-57`

---

## Claim 13: "four of the five dispatch steps link it, and the fifth … says 'installed' and follows Stage 1's steps"

**Location:** `RD:64`
**Type:** Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five steps that hand over a skill file; does not establish that the fifth restates the own-files clause (it inherits it).

Links are at `CR:489`, `CR:919`, `DR:194` and `DR:261`. `CR:1076-1077` reads "same mechanics as a Stage-1 replicate: give it the installed `code-fact-check` skill file by path". (Excerpt ends inside Stage 2.5 step 3; the remainder to `:1092` was read.) The "What exists" list at `RD:37-38` matches.

**Evidence:** `CR:487-497`, `CR:1076-1092`

---

## Claim 14: "Uses that mean the working copy on purpose" table

**Location:** `RD:68-76`
**Type:** Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers path handling in the harness and self-eval; no report was generated.

- `test/skills/generate-reports.bash:146`: `SKILL_FILE="$SCRIPT_DIR/../../skills/${SKILL}/SKILL.md"`, passed at `:272` by `--system-prompt-file`.
- There are 23 `runner.bash` files, none for the two changed skills. A missing runner exits 1, so the harness cannot run them.
- The personas runner takes `$REPO_ROOT/skills/ai-personas-critique/personas.md`.
- `skills/self-eval/SKILL.md` Step 1: "Given a name without a path, look in `skills/` first".

**Evidence:** `test/skills/generate-reports.bash:146-162`, `skills/self-eval/SKILL.md:28-38`

---

## Claim 15: Search result: "No other text sends a reviewer to a checkout's skill file", and the five listed items

**Location:** `RD:80-86`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `workflows/`, `patterns/`, `guides/` and `scripts/` by grep, and the router skills by targeted reading; does not prove no differently worded text exists elsewhere in `skills/`.

- **Item 1:** nine router skills hold the wording, e.g. `skills/pr-prep/SKILL.md:19-21`: "the installed copy at … or this repo's own file when working inside claude-workflows".
- **Item 2:** `workflows/pr-prep.md:233`: "`scripts/lite-review.py` is the same file."
- **Item 3:** `scripts/build-loop.sh:2478` starts "Each review pass of that loop".
- **Item 4:** `chat-synthesis.md` has no `Skill file:` hit.
- **Item 5:** 5+4 = 9 loops read the file without loading the skill, consistent with 151 (now 152).

**Evidence:** `workflows/pr-prep.md:227-233`, `scripts/build-loop.sh:2478`, `S/cause2.out`

---

## Claim 16: Failure-pattern and prior-study references (FP-066, FP-067; "third item"; 126)

**Location:** `RD:5`, `RD:18`, `RD:90-91`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited entries; does not check that no other failure pattern is relevant.

`docs/failure-patterns.md:209-210` reads "repo-skills-never-registered-in-any-container-session" and "builtin-name-collision-disguises-missing-skill". The write-guard study's item 3 (`:298`) says "126 recorded briefs in 30 days named a worktree's".

**Evidence:** `docs/failure-patterns.md:209-210`, `docs/working/research-2026-12-23-write-guard-write-detection.md:298`

---

## Claim 17: "With the old skill text put back, all five fail, and 27 single changes … (13 in code-review, 14 in draft-review) each fail at least one"

**Location:** `RD:104`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the author's 27 mutations and `main`'s skills; does not show that every other weakening of the wording is caught.

- With the branch's skills, 9 of 9 pass (exit 0).
- With `skills/` from `main`, cases 5 to 9 fail and 1 to 4 pass (exit 1).
- The mutation script reports `13 per skill; survived 0`, plus one extra mutation for draft-review (exit 0).

Commands: `bats test/skills/subagent-context-delivery.bats` (2026-12-24T08:00:47Z) and `python3 ../m.py` (08:01:37Z), both in cwd `S/t`.
**Evidence:** `S/bats-new.txt`, `S/bats-old.txt`, `S/mut.txt`

---

## Claim 18: The count recipe runs, and its output supports each reading step

**Location:** `RD:111-156`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed counts, start time, loaded flag and path; the 141 denominator is not printed, and the doc does not say it is.

- It printed `{'other': 6, 'installed': 1599, 'worktree': 126}`, 13 transcripts, then one line each with start time, `loaded` or `not loaded`, and path. Nine are loaded and four are not.
- The `loaded` regex agreed with a structured JSON parse on all 156 transcripts checked.

Command: `python3 recipe.py` (extracted verbatim from the doc), cwd `S`, 2026-12-24T08:00:18Z, exit 0, empty stderr.
**Evidence:** `S/recipe.out`, `S/recipe.err`, `S/recipe.py`

---

## Claim 19: Every link to the rule resolves, and the rule agrees with the rest of each skill

**Location:** `CR:14,39,209,278,489,919`; `DR:14,32,97,130,194,261,387,476`; `skills/code-review/references/rubric.md:62`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers anchors, the missing-skill rule, dispatch, paste and plan steps, and rubric placement; does not cover `chat-synthesis.md`, which the doc lists as lacking the line.

- Each skill has one `### Which copy an agent follows` heading. `rubric.md` links `../SKILL.md#which-copy-an-agent-follows`, which is the right relative path.
- The clause agents receive says own files "come from that same copy". It therefore fits both the installed and the fallback case, matching `CR:51-52`: "Its own files then come from that same copy".
- `rubric.md:61-64` puts the line "directly under the template's `**Scope:**` line, above any Carried forward table". That fits `:249-250`, where the table goes "directly under the status line, before `## 🔴 Must Fix`".

**Evidence:** `CR:39-57`, `CR:487-497`, `DR:32-50`, `skills/code-review/references/rubric.md:61-64`

---

## Claim 20: The `Skill file:` line leaves the rubric grammar intact

**Location:** `RD:44`
**Type:** Invariant
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `rubric_parse` on one sample holding the line under Scope; does not cover every rubric shape.

The sample parsed to `row red R1 fixed` and `runs ok 1, 3`, with no `bad` record.

Command: `bash -c '. scripts/lib/rubric-check.sh; rubric_parse FILE'`, cwd the worktree, about 2026-12-24T08:02Z, exit 0. The output was printed, not saved, and the sample file was removed.
**Evidence:** `scripts/lib/rubric-check.sh:98`

---

## Claim 21: Test-file comments ("Nine build loops …", "on one line", "Two dispatch steps per skill … each linking the rule")

**Location:** `BATS:63-73`, `BATS:135`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comments as written; the Stage 2.5 dispatch is a third code-review step, and the same test checks it separately.

Nine is confirmed by claim 3. `copy_rule` ends in `tr -s '[:space:]' ' '`, which joins lines. The case that requires exactly 2 linked steps per skill passes.

Command: as claim 17 (exit 0).
**Evidence:** `BATS:70-73`, `BATS:132-144`, `S/bats-new.txt`

---

## Claim 22: Commit-message claims (325e6608, 8235ea29, 9b3ee059, 175b3e74, 2ba463f6)

**Location:** `git log main..HEAD`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each message against its own commit and the rubric; does not check review agents' transcripts for the "all on installed skill files" note.

- **325e6608:** 13 loops, 126 briefs and nine loaded match claims 1 to 3.
- **9b3ee059:** at 8235ea29 the clause read "files the skill links to or names come from the installed copy too", so it did send `docs/` files there. The new clause lists the folders, adds `workflows/`, and leaves `docs/` to the project. `DR:387` gives the chat format its place.
- **175b3e74 and 2ba463f6:** the rubric has A1 to A8 (8 ambers), then A9 to A14 (6), no reds, and `Fact-check runs: 1, 3`. Its Confirmed Good section records that the submitted-claims stage was not run.

**Evidence:** `CR:45-47`, `DR:387`, `docs/reviews/code-review-rubric-2026-12-23-review-briefs-installed-skills.md:1-8`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 12a** (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:61`): a newly added critic is not dispatched by default (fixed taxonomy, `--include` only). Say "a new critic, if it is included in the review, is followed as the branch wrote it". It overstates the risk, so it does not hide one.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a full code fact-check report, structured per the code-fact-check skill, returned as your final message.
- **Answered:** yes. Every item in the claims brief was checked, by rerunning it where it can be run. Counts drifted only by this review's own agents (+13 installed briefs, +1 loop).
- **Out of scope:** the full test suite (already running elsewhere); whether the chosen fallback is the right design; the earlier review reports' own text.
- **Escalate:** nothing blocking. Three outputs were printed but not saved to a file (claims 6, 7 and 20); the scripts for 6 and 7 are in `S` to rerun, while claim 20's sample must be recreated. The exit codes of `count.py`, `extra.py` and `follow.py` were not separately recorded.
