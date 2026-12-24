Commit: 175b3e74

# Code Fact-Check Report

**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-23-review-briefs-installed-skills`
**Scope:** branch `fix/review-briefs-installed-skills` vs main (research doc, both skills, `references/rubric.md`, the bats file, commit messages 325e6608 and 8235ea29). `docs/reviews/` files are out of scope.
**Checked:** 2026-12-23
**Total claims checked:** 21
**Summary:** 18 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Abbreviations:
- `RD` = `docs/working/research-2026-12-23-review-briefs-installed-skills.md`
- `FC` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/fc-r1` (working directory and captured output of every executed claim; times are -08:00)

No claim matches an entry in `docs/reviews/hallucination-patterns.md`. No new fabrication was found, so nothing needs adding to it.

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

---

## Claim 2: "Nine of the 13 had loaded `code-review`"; "The other four never loaded the skill and read the checkout's … as a file"; "Of the ten … four"; "Of those 141, 131 …, nine …, and one only a bare relative path"; "nine of the 151 loops"

**Location:** `RD:19-21`, `RD:86`, `RD:4` ("had just loaded")
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all listed counts and the load-before-dispatch order; does not establish why any loop chose its path (the doc marks that [inferred]).

- Nine worktree loops called the Skill tool before their first reviewer dispatch. All nine were given base directory `/home/node/.claude/skills/code-review`.
- The four that did not load it opened the checkout's file with Read or `sed` before dispatching.
- Ten loops never loaded the skill: 4 named a worktree copy, 5 installed, 1 relative. Nine of the ten read the checkout's file.
- 142 loops now show as loaded: 132 installed (one also uses a relative path), 9 worktree, 1 relative. That is one more installed loop than the doc's 141, which is drift.

(Paraphrased — no quote available because the evidence is transcript records.)

**Evidence:** `FC/cause2.out`, `FC/order.out`; `python3 readas.py` (23:51:16, exit 0) → `FC/readas.out`

---

## Claim 3: "The line that introduces the sub-skills offered 'the repo's `skills/` inside claude-workflows'"; the loop prompt starts every command in its worktree, names no `SKILL.md`, and names `rubric.md` by relative path

**Location:** `RD:25`, `RD:27`, `RD:84`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the texts quoted; does not establish that they caused the choice.

- main's `skills/code-review/SKILL.md:14` has "the repo's `skills/` inside claude-workflows".
- `scripts/build-loop.sh:2474` has `start every command with "cd $DIR &&"`.
- `scripts/build-loop.sh:2478` starts "Each review pass of that loop" and names `(skills/code-review/references/rubric.md)`.
- A search of the prompt text (`:2466-2500`) finds no `SKILL.md` (paraphrased — no quote available because the claim covers absence of text).
- `rubric.md` does define severity (`:387`, "### Unified Severity Mapping") and status words (`:224`, "### Status words").

**Evidence:** `scripts/build-loop.sh:2474-2478`, `skills/code-review/references/rubric.md:224`, `skills/code-review/references/rubric.md:387`

---

## Claim 4: "The dispatch steps asked for 'the file this session loaded'"

**Location:** `RD:26` (same quotation at `RD:20`)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the quotation's wording; the described meaning is right in all four old steps.

The quoted string is not in either old skill. main has "skill file this session loaded" (`skills/code-review/SKILL.md:466`, `skills/draft-review/SKILL.md:171`) and "skill file as this session loaded it" (`:894`, `:235`). Precise version: quote "skill file this session loaded", or drop the quotation marks. This is minor.

**Evidence:** `main:skills/code-review/SKILL.md:466`, `main:skills/code-review/SKILL.md:894`, `main:skills/draft-review/SKILL.md:171`, `main:skills/draft-review/SKILL.md:235`

---

## Claim 5: "Of the 12 branches …, two changed the `code-review` skill …, and no merge found changed a fact-check or critic skill file"

**Location:** `RD:31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each branch's landing merge on main; does not establish what a branch held mid-review or whether its base was newer than the release (the doc states the second limit).

- The 13 transcripts name 12 distinct worktrees; `dev-cycle-one-decision-entries` appears twice. All 12 have a landing merge.
- 9e746c8f (`fact-check-report-names`) and 411fa72c (`critic-report-names`) each change `skills/code-review/SKILL.md` and `references/rubric.md`.
- 8a9f9a84 and e4977f85 change only `skills/dev-cycle/SKILL.md` under `skills/`. The other eight change nothing there.

(Paraphrased — no quote available because this comes from `git diff --name-only <merge>^1 <merge> -- skills` over 12 merges.)

**Evidence:** merges e80b11b7, fb75ff9e, dcb63ad5, 8a9f9a84, 9e746c8f, 411fa72c, 8335858c, e28999d5, 77aafe9a, 302af0cc, e4977f85, 6453f6e3

---

## Claim 6: "Of 1,565 agents given an installed skill file, 11 opened the checkout's `patterns/orchestrated-review.md` with the Read tool"

**Location:** `RD:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Read-tool opens only; does not cover opens through Bash, or purpose (the doc says purpose was not checked).

The re-run gives 1,572 agents and 11 opens; the +7 is drift. The same run shows other checkout files read that the doc does not mention: 61 agents a `SKILL.md`, 2 `references/rubric.md`, 1 `references/override-log.md`, 1 `references/reader-brief.md`. (Paraphrased — no quote available because the evidence is transcript records.)

**Evidence:** `python3 follow.py` (23:47:51, exit 0) → `FC/follow.out`

---

## Claim 7: What exists, Invariants and Prior art (steps that hand over a skill file; the installed link is root-owned; the rubric grammar is kept; Gate 1h; Step 3.5)

**Location:** `RD:37-49`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the listed steps, this container's links and the rubric parser; does not establish the layout on other hosts.

- `~/.claude/skills` links to `/opt/claude-workflows/skills`, owned by root and read-only. `~/.claude/skills/code-review/../../patterns/orchestrated-review.md` opens. (Paraphrased — no quote available because the claim is about directory layout.)
- Decision 022: "Gate 1h now reads `/opt/claude-workflows/skills/code-review/SKILL.md` instead, and warns loudly when it has to fall back to the branch copy" (`docs/decisions/022-claude-workflows-payload-in-cc-isolated.md:67-68`).
- Step 3.5: "never the reviewed branch's own `scripts/` copy" (`skills/code-review/SKILL.md:193`).
- I added a `Skill file:` line under the Scope line of a copy of this branch's rubric. `rubric_parse` gave byte-identical output.

**Evidence:** `bash rub.sh` (23:50:53, exit 0) → `FC/rub.out`; `docs/decisions/022-claude-workflows-payload-in-cc-isolated.md:64-68`; `skills/code-review/SKILL.md:193`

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

---

## Claim 9: "one section in each skill's Dependencies block; every dispatch step links it"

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

---

## Claim 10: The "Uses that mean the working copy on purpose" table

**Location:** `RD:68-76`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers how each use picks its file; no live report generation was run (it needs a live `claude`).

- `SKILL_FILE="$SCRIPT_DIR/../../skills/${SKILL}/SKILL.md"` (`test/skills/generate-reports.bash:146`) is passed with `--system-prompt-file "$SKILL_FILE"` (`:272`). A skill with no runner is refused.
- There are 23 runners, none for the two changed skills (paraphrased — no quote available because the claim is about directory layout).
- `PERSONAS_CATALOG="$REPO_ROOT/skills/ai-personas-critique/personas.md"` (`test/skills/ai-personas-critique/runner.bash:9`).
- Self-eval: "look in `skills/` first, then `workflows/`" (`skills/self-eval/SKILL.md:35`).

**Evidence:** `test/skills/generate-reports.bash:146-157`, `test/skills/generate-reports.bash:272`, `skills/self-eval/SKILL.md:28-38`

---

## Claim 11: "No other text sends a reviewer to a checkout's skill file", and items 1, 2, 4 and 5 of the search

**Location:** `RD:80-86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers pattern searches of the five folders and the items' quotations (item 3 is Claim 3, item 5's count is Claim 2); does not rule out text phrased in a way the patterns miss.

- Item 1: the nine workflow routers carry "or this repo's own file when working inside" claude-workflows, for example `skills/pr-prep/SKILL.md:19-20`.
- Item 2: "(In claude-workflows itself, `scripts/lite-review.py` is the same file.)" (`workflows/pr-prep.md:233`).
- Item 4: `chat-synthesis.md` holds no "skill file" or "installed" text (paraphrased — no quote available because the claim covers absence of text).
- Item 5: the loop prompt says each pass "is a run of the code-review skill (/code-review)" (`scripts/build-loop.sh:2478`).

**Evidence:** `skills/pr-prep/SKILL.md:19-20`, `skills/divergent-design/SKILL.md:42-43`, `workflows/pr-prep.md:233`, `scripts/build-loop.sh:2478`

---

## Claim 12: FP-066 and FP-067 "are about repo skills that were not registered in a session"

**Location:** `RD:90-91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two log entries; does not establish how long the fault went unnoticed.

The symptoms read "repo-skills-never-registered-in-any-container-session" and "builtin-name-collision-disguises-missing-skill".

**Evidence:** `docs/failure-patterns.md:209-210`

---

## Claim 13: "With the old skill text put back, all five fail, and nine single changes of the new wording in each skill each fail at least one"

**Location:** `RD:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers old text from main and my own 13 single changes per skill, not the author's exact nine; does not establish that every possible weakening is caught.

- With `skills/` from main and this branch's tests, cases 5 to 9 (the five new ones) all fail.
- With the branch's text, the changed bats file, `code-review-context-delivery.bats` and `code-review-format-contract.bats` pass, 44 of 44.
- All 26 single changes (13 per skill) applied, and each failed exactly one case.
- In the first runs, cases 1 to 3 failed only because my scratch copy lacked `workflows/`. They pass once it is added.

**Evidence:** `bats test/skills/subagent-context-delivery.bats` in `FC/old` (23:48:25, exit 1) → `FC/bats-old.out`; the three bats files in `FC/new` (23:50:53, exit 0) → `FC/bats-new2.out`; `python3 ../mut.py` in `FC/new` (23:49:11, exit 0) → `FC/mut.out`

---

## Claim 14: The count recipe "prints the counts, then one line for each transcript …: when it started, whether it had loaded `code-review`, and its path", and the reading steps under it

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

---

## Claim 15: "Every agent follows the installed skill file …"; files come from "`$HOME/.claude/`"; every link to the rule resolves

**Location:** `skills/code-review/SKILL.md:39-47`, `skills/draft-review/SKILL.md:32-40`, `skills/code-review/references/rubric.md:61-64`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers path and anchor resolution for the four kinds of file the rule lists; does not establish that agents obey the rule.

- `$HOME/.claude/` holds `skills/code-review/references/rubric.md`, `skills/ai-personas-critique/personas.md`, `patterns/orchestrated-review.md` and `guides/skill-recovery.md` (paraphrased — no quote available because the claim is about directory layout).
- The heading "### Which copy an agent follows" occurs once in each skill, so `#which-copy-an-agent-follows` resolves there. `../SKILL.md#which-copy-an-agent-follows` in `references/rubric.md:62` resolves to the code-review one.

**Evidence:** `skills/code-review/SKILL.md:39`, `skills/draft-review/SKILL.md:32`, `skills/code-review/references/rubric.md:62`

---

## Claim 16: Dispatch clause: "files the skill links to or names come from the installed copy too"

**Location:** `skills/code-review/SKILL.md:491-492`, `skills/code-review/SKILL.md:917`, `skills/draft-review/SKILL.md:194-195`, `skills/draft-review/SKILL.md:260`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the clause as an agent would receive it, without the rule section; no run showed an agent misled by it.

The rule section limits the files with a list: "(`references/`, `personas.md`, `patterns/`, `guides/`)" (`skills/code-review/SKILL.md:45`). The dispatch clauses drop that limit. The skill handed over in Stage 1 also names project files, for example "read `docs/reviews/hallucination-patterns.md` if it exists" (installed `code-fact-check/SKILL.md:57`). There is no `docs/` in the installed copy (paraphrased — no quote available because the claim covers an absent directory). Read literally, the clause points such files at a place where they do not exist, so an agent could take the pattern log as absent. Precise version: "the skill's own files (`references/`, `personas.md`, `patterns/`, `guides/`) come from the installed copy too". The bats case at `test/skills/subagent-context-delivery.bats:136-137` pins the current phrase.

**Evidence:** `skills/code-review/SKILL.md:45-47`, `skills/code-review/SKILL.md:491-492`, `/home/node/.claude/skills/code-fact-check/SKILL.md:57`

---

## Claim 17: The fallback rule agrees with the missing-skill rule, plan step, paste rule and rubric placement

**Location:** `skills/code-review/SKILL.md:49-55`, `skills/draft-review/SKILL.md:42-48`, `skills/code-review/references/rubric.md:61-64`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the texts named; does not establish what happens when a "Required (always run)" skill such as `code-fact-check` has no file at all, where "skip that skill" is the only instruction. The parser check is Claim 7.

- Missing skill: "finds no file for a listed skill, skip it and note the gap" (`skills/code-review/SKILL.md:207`; same sense at `skills/draft-review/SKILL.md:95`).
- Plan step: "Any agent whose skill file is not the installed one" (`:276`; `skills/draft-review/SKILL.md:128`).
- Paste stays limited to "only when the agent cannot reach the path".
- The Carried forward table goes "directly under the status line" (`references/rubric.md`, "Carried forward table"), which is the Scope line. The new text settles the order: "above any Carried forward table" (`:63`).

**Evidence:** `skills/code-review/SKILL.md:207`, `skills/code-review/SKILL.md:276`, `skills/draft-review/SKILL.md:95`, `skills/draft-review/SKILL.md:128`, `skills/draft-review/SKILL.md:470-471`, `skills/code-review/references/rubric.md:61-64`, `skills/code-review/references/rubric.md:247-252`

---

## Claim 18: "Nine build loops whose session had loaded the installed code-review skill still briefed their reviewers with the reviewed worktree's skill files; the wording allowed both copies"

**Location:** `test/skills/subagent-context-delivery.bats:62-64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count and the old wording; does not establish cause.

The count is Claim 2's. main's introducing line names both "`~/.claude/skills/` when installed" and "the repo's `skills/` inside claude-workflows".

**Evidence:** `FC/order.out` (command, time and exit code as in Claim 1); `main:skills/code-review/SKILL.md:14`

---

## Claim 19: "The rule's section of file $1 on one line"; "Two dispatch steps per skill (fact-check, critics), each linking the rule"

**Location:** `test/skills/subagent-context-delivery.bats:69`, `test/skills/subagent-context-delivery.bats:133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two named steps per skill; code-review's third dispatch (Stage 2.5) links nothing and is pinned separately for "installed" only.

The case asserts `[ "$n" -eq 2 ]` for the linking steps and passes for both skills. The Stage 2.5 text is checked at the end of the same case: "give it the installed `code-fact-check` skill file by path".

**Evidence:** `FC/bats-new2.out` (command, time and exit code as in Claim 13); `test/skills/subagent-context-delivery.bats:130-142`

---

## Claim 20: Commit 325e6608: "13 build loops handed over the reviewed worktree's copy (126 briefs), nine of them after loading the installed skill"; both skills state one rule

**Location:** commit message 325e6608
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the message against that commit's own tree; its fallback wording is superseded by 8235ea29.

Counts are as in Claims 1 and 2. At that commit the fallback read "or else the checkout's, and never quietly", and asked the run to say "that the branch could have edited it", as the message describes.

**Evidence:** `325e6608:skills/code-review/SKILL.md:39-55`; `FC/order.out` (as in Claim 1)

---

## Claim 21: Commit 8235ea29: the fallback "no longer follows another project's own skills/ folder"; the rule covers files named without a link; "the dispatch steps pass it on"; "one fixed form that both rubric formats mention"

**Location:** commit message 8235ea29
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text changes; Stage 2.5 passes the linked-files rule on only by reference to Stage 1 (Claim 9), and the loaded-copy residue of Claim 8 applies.

- "in claude-workflows only, the checkout's. If none does, skip that skill and name the gap" (`skills/code-review/SKILL.md:51-52`).
- "The files a skill links to or names (… `guides/`)" (`:45`).
- `Skill file: <name> from <path>, not installed` (`:54`) is the same in both skills, and both rubric formats mention it (`references/rubric.md:62`, `skills/draft-review/SKILL.md:470`).

**Evidence:** `skills/code-review/SKILL.md:45-55`, `skills/code-review/references/rubric.md:61-64`, `skills/draft-review/SKILL.md:470-471`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 4** (`RD:26`, `RD:20`): "the file this session loaded" is not a verbatim quotation; the old text says "skill file this session loaded".
- **Claim 9** (`RD:64`): four of five dispatch steps link the rule; Stage 2.5 step 3 (`skills/code-review/SKILL.md:1070`) does not.
- **Claim 16** (`skills/code-review/SKILL.md:491` and three more steps): the dispatch clause drops the rule's file list, so read literally it also covers project files such as `docs/reviews/hallucination-patterns.md`, which have no installed copy.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** "a full code fact-check report, structured per the code-fact-check skill, returned as your final message."
- **Answered:** Every item in the claims brief was checked against code, git history or recorded transcripts. The counts, the recipe and the test claims were re-run. No claim is wrong; three need tightening.
- **Out of scope:** `docs/reviews/` records, commit 175b3e74's message, design quality, a full test run (one is already going in the working copy), and live report generation.
- **Escalate:** Claim 16 is the only finding in shipped skill text, so decide on it before merge. Changing it means changing the pinned phrase in the bats file too. Claims 4 and 9 are one-line edits to the research doc.
