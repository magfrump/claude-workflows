Commit: 175b3e74

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-review-briefs-installed-skills (claude-workflows, branch fix/review-briefs-installed-skills)
**Scope:** full branch diff `main...HEAD` (docs/reviews/ files read as records, not checked as claims) plus the three commit messages
**Checked:** 2026-12-23 (runs stamped 2026-12-24 07:47–07:51 UTC)
**Total claims checked:** 22
**Summary:** 20 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Abbreviations:
- `RD` = `docs/working/research-2026-12-23-review-briefs-installed-skills.md`
- `CR` = `skills/code-review/SKILL.md`
- `DR` = `skills/draft-review/SKILL.md`
- `T` = `test/skills/subagent-context-delivery.bats`
- `$OUT` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/fc-r3`, which holds every captured output

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "2,174 dispatches"; "1,586 / 126 / 6"; "13 transcripts, each a build loop. No transcript mixed the two"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:10-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts by first-named reviewer skill file, the loop label, and that no transcript has both installed and worktree as first-named copies; does not establish that the first-named file was always the one handed over (RD states that as its method).
**Legibility-target:** for-orchestrator-synthesis

The rerun gives 2,181 dispatches: 1,593 installed, 126 worktree, 6 relative. The seven extra are this loop's own later dispatches: seven briefs for this branch, all naming `/home/node/.claude/`. All 13 worktree transcripts classify as build loops, and none also has an installed first-named copy. The write-guard study gives the same figure: "126 recorded briefs in 30 days named a worktree's" (`docs/working/research-2026-12-23-write-guard-write-detection.md:298`).

**Evidence:** `$OUT/count.out`, `$OUT/mix.out`. Commands `python3 count.py` and `python3 mix.py`, cwd `$OUT`, exit 0, 07:47 and 07:51 UTC. Time-varying input: `~/.claude/projects`, as of those times.

---

## Claim 2: "Nine of the 13 had loaded `code-review`…"; "The other four never loaded the skill and read the checkout's…"; "Of the ten… four…; of the 141 that did, nine"; "131 named the installed copy, nine a worktree's, and one only a bare relative path"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:19-21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the loop split by skill load and by copy, and the base directory recorded for the nine; does not establish why any loop chose its copy (RD marks that [inferred]).
**Legibility-target:** for-orchestrator-synthesis

- **Not loaded:** 5 installed + 1 relative + 4 worktree = 10. All four worktree loops show a checkout read of `code-review/SKILL.md`.
- **Loaded:** now 142 (132 installed, 9 worktree, 1 relative). That is one more installed loop than RD's 141, which fits the expected drift.
- **Base directory:** all nine worktree loops that loaded the skill show `/home/node/.claude/skills/code-review`.

**Evidence:** `$OUT/cause2.out`, `$OUT/mix.out`. Command `python3 cause2.py`, cwd `$OUT`, exit 0, 07:48 UTC.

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

---

## Claim 5: "Of the 12 branches…, two changed the `code-review` skill (…both `SKILL.md` and `references/rubric.md`), and no merge found changed a fact-check or critic skill file"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the final merge of each of the 12 branches against its first parent; does not establish that a branch's copy equalled the installed release at review time (RD says this was not checked).
**Legibility-target:** for-orchestrator-synthesis

All 12 branches have a merge. 9e746c8fb and 411fa72c1 changed `skills/code-review/SKILL.md` and `references/rubric.md`. The only other skill file changed is `skills/dev-cycle/SKILL.md` (8a9f9a840, e4977f855), which is not a reviewer's file. Two of the 13 loops served `dev-cycle-one-decision-entries` (paraphrased — no quote available because the evidence is `git diff --name-only` over 12 merges).

**Evidence:** merges e80b11b70, fb75ff9e3, dcb63ad5c, 8a9f9a840, 9e746c8fb, 411fa72c1, 8335858c3, e28999d58, 77aafe9af, 302af0cca, e4977f855, 6453f6e30; `$OUT/cause2.out`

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

---

## Claim 8: the design-choice paragraph and table (H1, H2, S3, criterion 3, "it is Gate 1h's old behaviour", the fallback order)

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:53-61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the paraphrases of H1, H2, S3 and criterion 3, the match to Gate 1h, and that the stated order equals the skill text; does not endorse the judgment "The third dominates (Path A)". The table itself scores option 2 "yes" on H1 and H2, where option 3 has only disclosure.
**Legibility-target:** for-orchestrator-synthesis

- **H1:** "Code that gates, reviews or bounds a change runs from a copy that change cannot edit".
- **H2:** "refuses and names what went unenforced".
- **S3:** "Reuse the existing reviewed mechanism… before adding a second" (all three in `docs/constraints.md`).
- **Criterion 3:** "the run does not quietly use the branch's file… Neither H2 (a gap is named) nor use on a host without the installed skills is broken" (the brief).

The Path A label is defined in `workflows/divergent-design.md:321` as "one approach dominates (>80% confidence)", so it is a confidence judgment and not a checkable fact. Confidence is Medium for that reason.

**Evidence:** `docs/constraints.md`, `docs/working/briefs/2026-12-23-review-briefs-installed-skills.md`, `workflows/divergent-design.md:321`, `skills/code-review/SKILL.md:49-55`

---

## Claim 9: "every dispatch step links it"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:64`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers links to `#which-copy-an-agent-follows` from the steps RD:37-38 lists; does not say the unlinked step uses the wrong copy.
**Legibility-target:** for-author

Four of the five dispatch steps link the rule (`skills/code-review/SKILL.md:487`, `:915`; `skills/draft-review/SKILL.md:192`, `:258`). Stage 2.5 step 3, which RD:37 itself lists as handing over a skill file, does not: "same mechanics as a Stage-1 replicate: give it the installed `code-fact-check` skill file by path" (`skills/code-review/SKILL.md:1070-1071`; excerpt ends inside step 3, whose remainder was read and has no link). It says "installed" and inherits Stage 1's mechanics. Precise version: "each Stage 1 and Stage 2 dispatch step links it; Stage 2.5 inherits it from Stage 1".

**Evidence:** `skills/code-review/SKILL.md:485-492`, `skills/code-review/SKILL.md:913-918`, `skills/code-review/SKILL.md:1070-1082`, `skills/draft-review/SKILL.md:190-195`, `skills/draft-review/SKILL.md:256-260`

---

## Claim 10: "Uses that mean the working copy on purpose" table

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:68-76`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each listed use reads; does not establish a live run of `generate-reports.bash` or `/self-eval`.
**Legibility-target:** for-orchestrator-synthesis

- **`generate-reports.bash`:** `SKILL_FILE="$SCRIPT_DIR/../../skills/${SKILL}/SKILL.md"` (`:146`) and `claude_args+=(--system-prompt-file "$SKILL_FILE")` (`:272`, on the `skill` arm only; the no-workflow arm passes no skill file).
- **Runners:** there are 23 `runner.bash` files, none for or naming the two changed skills. `ai-personas-critique` uses `PERSONAS_CATALOG="$REPO_ROOT/skills/ai-personas-critique/personas.md"` (`:9`).
- **`/self-eval`:** accepts "File path: `skills/fact-check/SKILL.md`…" or a skill name (`skills/self-eval/SKILL.md:30-33`).

**Evidence:** `test/skills/generate-reports.bash:146`, `test/skills/generate-reports.bash:271-273`, `test/skills/ai-personas-critique/runner.bash:9`, `skills/self-eval/SKILL.md:28-41`

---

## Claim 11: the search result ("No other text sends a reviewer to a checkout's skill file") and its five listed items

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

---

## Claim 12: Gotchas: FP-066 and FP-067 "are both about repo skills that were not registered in a session"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:90-93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries and that `docs/failure-patterns.md` is unedited; does not cover the draft FP entry's classification.
**Legibility-target:** for-orchestrator-synthesis

The entries read "repo-skills-never-registered-in-any-container-session" and "builtin-name-collision-disguises-missing-skill" (`docs/failure-patterns.md:209-210`). The branch touches none of the brief's out-of-scope files (paraphrased — no quote available because `git diff --stat` on them is empty).

**Evidence:** `docs/failure-patterns.md:209-210`

---

## Claim 13: "With the old skill text put back, all five fail, and nine single changes of the new wording in each skill each fail at least one"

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

---

## Claim 14: the count recipe ("prints the counts, then one line for each transcript…: when it started, whether it had loaded `code-review`, and its path") and its reading steps

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:111-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that it runs, its output, the `loaded` regex on today's records, and each reading step; does not establish that the transcript format will be the same in a month, and it does not print the "141" total.
**Legibility-target:** for-orchestrator-synthesis

It prints 1,593 / 126 / 6 and 13 transcripts, each with a start time, a flag and a path: nine "loaded", four "not loaded". That matches Claim 2. The strict regex and a looser one that accepts any argument order agree on every review-dispatching transcript. `other` is 6 today, all relative paths. By its code, `other` would also take main-checkout copies: `else "worktree" if ".worktrees/" in p else "other"`.

**Evidence:** `$OUT/recipe.out`, `$OUT/mix.out`. Command `bash recipe.sh` (the block extracted verbatim), cwd `$OUT`, exit 0, 07:47 UTC, over `~/.claude/projects` as of then.

---

## Claim 15: "Every agent follows the **installed** skill file, `$HOME/.claude/skills/<name>/SKILL.md`… The files a skill links to or names (`references/`, `personas.md`, `patterns/`, `guides/`) come from the installed copy too, under `$HOME/.claude/`"

**Location:** `skills/code-review/SKILL.md:41-47`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that these paths exist in the installed copy, in both skills' rule text; does not cover named files outside the four listed kinds.
**Legibility-target:** for-orchestrator-synthesis

The installed skill folders, `personas.md`, `patterns/orchestrated-review.md` and `guides/skill-recovery.md` all exist under `~/.claude` (paraphrased — no quote available because the claim is about directory layout). Two residues:
- `workflows/` is named by `fact-check` and `tech-debt-triage`. It is installed, but the rule does not list it.
- `docs/working/fn-trace-skill-levers-2026-08-21.md`, cited by `code-fact-check` and `security-reviewer`, has no installed copy, because the payload has no `docs/`.

**Evidence:** `skills/code-review/SKILL.md:39-47`, `skills/draft-review/SKILL.md:32-40`

---

## Claim 16: every `#which-copy-an-agent-follows` link resolves

**Location:** `skills/code-review/SKILL.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all 12 links in the two skills and `references/rubric.md`; does not cover other links.
**Legibility-target:** for-orchestrator-synthesis

The heading "### Which copy an agent follows" occurs once in each skill (`skills/code-review/SKILL.md:39`, `skills/draft-review/SKILL.md:32`). `rubric.md:62` links `../SKILL.md#which-copy-an-agent-follows`, which is the right relative path.

**Evidence:** `skills/code-review/SKILL.md:14`, `:207`, `:276`, `:487`, `:915`; `skills/draft-review/SKILL.md:14`, `:95`, `:128`, `:192`, `:258`, `:470`; `skills/code-review/references/rubric.md:62`

---

## Claim 17: the fallback rule agrees with the missing-skill rule, plan step, dispatch steps and paste rule in both skills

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

---

## Claim 18: the `Skill file:` line goes "directly under the template's `**Scope:**` line, above any Carried forward table" (and under draft-review's `**Draft:**` line)

**Location:** `skills/code-review/references/rubric.md:61-64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both anchor lines exist, that the order against the Carried forward table is settled, and that the rubric reader accepts it; does not cover `test/skills/code-review-format-contract.bats`.
**Legibility-target:** for-orchestrator-synthesis

The template's `**Scope:**` line is also the status line. The Carried forward section says it "goes directly under the status line" (`skills/code-review/references/rubric.md:250`), and the new text's "above any Carried forward table" settles the order. draft-review's template has a `**Draft:** [title] | …` line. The parse run is the one in Claim 7.

**Evidence:** `skills/code-review/references/rubric.md:61-64`, `skills/code-review/references/rubric.md:247-250`, `skills/draft-review/SKILL.md:470-476`, `$OUT/rubparse.txt` (command, cwd, exit code and time as in Claim 7)

---

## Claim 19: test comments: "Nine build loops whose session had loaded the installed code-review skill still briefed their reviewers with the reviewed worktree's skill files; the wording allowed both copies"; "Two dispatch steps per skill (fact-check, critics), each linking the rule"

**Location:** `test/skills/subagent-context-delivery.bats:63-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comments and that the checks count two steps per skill; Stage 2.5's dispatch is pinned separately, for "installed" only and not for a link.
**Legibility-target:** for-orchestrator-synthesis

The nine loops are confirmed in Claim 2, and the old wording in Claims 3 and 4. The last case asserts `[ "$n" -eq 2 ]` for each skill, then greps Stage 2.5 for "give it the installed `code-fact-check` skill file by path". All cases pass.

**Evidence:** `test/skills/subagent-context-delivery.bats:60-141`, `$OUT/cause2.out`, `$OUT/new.txt` (commands, cwd, exit codes and times as in Claims 2 and 13)

---

## Claim 20: commit 325e6608: "13 build loops handed over the reviewed worktree's copy (126 briefs), nine of them after loading the installed skill… a run with no installed copy names the file it used and that the branch could have edited it"

**Location:** commit 325e6608
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and the rule text as of that commit; its fallback order was replaced by 8235ea29.
**Legibility-target:** for-orchestrator-synthesis

The counts match Claims 1 and 2. The commit's own text says to state "which file each such agent followed and, if it is in the repo under review, that the branch could have edited it".

**Evidence:** `325e6608:skills/code-review/SKILL.md:39-54`

---

## Claim 21: commit 8235ea29: the fallback no longer follows another project's `skills/`; files named without a link are covered; the dispatch steps pass it on; "one fixed form that both rubric formats mention"

**Location:** commit 8235ea29
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text at HEAD; "the dispatch steps" means the four Stage 1 and Stage 2 steps, with Stage 2.5 inheriting from Stage 1.
**Legibility-target:** for-orchestrator-synthesis

The rule reads "in claude-workflows only, the checkout's" and "links to or names (… `guides/`)". The fixed form is `Skill file: <name> from <path>, not installed`. Its note that RD lists what `chat-synthesis.md` and `build-loop.sh` still need matches RD search items 3 and 4.

**Evidence:** `skills/code-review/SKILL.md:45-55`, `skills/code-review/references/rubric.md:61-64`, `skills/draft-review/SKILL.md:470-471`

---

## Claim 22: commit 175b3e74: "all rows closed"; "0 red, 8 amber fixed; fact-check k=1 plus three critics, all on installed skill files"

**Location:** commit 175b3e74
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rubric rows and the recorded dispatches; does not judge whether each fix is adequate.
**Legibility-target:** for-orchestrator-synthesis

The rubric has no red rows, A1 to A8 read "Fixed", and C1 to C8 read Fixed or Acknowledged, with `Fact-check runs: 1`. The recorded briefs for pass 1 are one `code-fact-check`, one `security-reviewer`, one `performance-reviewer` and one `api-consistency-reviewer`, all under `/home/node/.claude/` (paraphrased — no quote available because transcript text is not to be copied).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-review-briefs-installed-skills.md`, `$OUT/rows.json` (from the `count.py` run in Claim 1)

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:26`): "the file this session loaded" is in quotation marks but is not the old text. Quote only "this session loaded", or drop the marks (also at `:20`).
- **Claim 9** (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:64`): "every dispatch step links it" is true of four of five. Stage 2.5 step 3 (`skills/code-review/SKILL.md:1070`) says "installed" but has no link.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion (restated verbatim):** a full code fact-check report, structured per the code-fact-check skill, returned as your final message.
- **Answered:** every item in the claims brief was checked. Counts, recipe, test and mutation claims were rerun in my scratch copy. The working copy is unchanged and no probe is still running.
- **Out of scope:** whether the design is right, including "The third dominates (Path A)"; how a live orchestrator behaves under the new wording; the full test suite.
- **Escalate:** nothing blocking. Both Mostly accurate items are one-line wording fixes in the research doc. For synthesis: Claim 15's residue (the rule's list omits `workflows/`, and two reviewer skills cite a `docs/` file that is not installed) and Claim 6's 61 checkout `SKILL.md` opens that the doc does not mention.
