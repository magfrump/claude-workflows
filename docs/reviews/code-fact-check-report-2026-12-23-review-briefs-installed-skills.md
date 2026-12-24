Commit: 2ba463f6

# Code Fact-Check Report

**Commit:** 2ba463f6
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-23-review-briefs-installed-skills
**Scope:** full branch, `main...HEAD`, and its commit messages
**Checked:** 2026-12-24
**Total claims checked:** 27
**Summary:** 23 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Merged from three replicates, most severe verdict wins. RD, CR, DR, BATS and S are each replicate's own abbreviations; see its report (`code-fact-check-report-r<N>-2026-12-23-review-briefs-installed-skills.md`).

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 4: The wording causes: "the repo's `skills/` inside claude-workflows", "this session loaded", "e.g. … when installed"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:25-26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quotations against main; does not establish causation, which the doc marks [inferred].

Main's `skills/code-review/SKILL.md:466-467` reads "the `code-fact-check` skill file this session loaded" and "(e.g. `$HOME/.claude/skills/code-fact-check/SKILL.md` when installed". Line 14 has "the repo's `skills/` inside claude-workflows".

**Evidence:** `skills/code-review/SKILL.md:14` (main), `skills/code-review/SKILL.md:466-467` (main), `skills/code-review/SKILL.md:894-895` (main)
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

---

## Claim 5: "The prompt names no `SKILL.md` … It does name `skills/code-review/references/rubric.md` by a relative path"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers today's prompt and the 13 loops' recorded prompts; does not establish whether the relative path influenced any loop.

- The current prompt matches. `scripts/build-loop.sh:2474` says `start every command with "cd $DIR &&"`, and `:2478` names `(skills/code-review/references/rubric.md)`.
- None of the 13 recorded prompts names a `SKILL.md`.
- Only 3 of the 13 recorded prompts name `rubric.md`: fact-check-report-names, critic-report-names and installer-test-hidden-process. The other 10 loops never saw that path.
- The sentence sits in the list of causes for those 13, so the precise version is "it now names … (3 of the 13 prompts did)".

**Evidence:** `scripts/build-loop.sh:2474`, `scripts/build-loop.sh:2478`, `S/ord.py`
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** none

---

## Claim 6: "Of the 12 branches …, two changed the `code-review` skill …, and no merge found changed a fact-check or critic skill file"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 7: Of 1,565 agents given an installed file, 11 opened the checkout's `patterns/orchestrated-review.md`, and 61 opened a checkout's `SKILL.md`

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Read-tool opens only; does not establish opens through Bash or the purpose of any open.

E3 gives 1,578 agents (it was 1,565), 11 and 61. Each is counted once per agent.

**Evidence:** `S/follow.out`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 8: "and 4 a file under its `references/`"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:33`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the number of distinct agents; does not establish why they opened the files.

The sentence counts agents, but 4 is a sum of agent-and-file pairs: rubric 2, override-log 1, reader-brief 1. A distinct-agent count gives 3, because one agent opened two files. The precise version is "3 a file under its `references/` (4 opens)". The point it supports is unaffected.

**Evidence:** `S/follow.out`, `S/fol2.py`
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r1+r3: the count is 2 + 1 + 1 = 4

---

## Claim 9: The installed copy has no `docs/`; `~/.claude/skills` links to a root-owned tree; `../../patterns/` resolves; every skill has an installed copy in this container

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:33`, `:39`, `:61`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this container and the installer's source list; does not establish the state of any actual bare host.

- `/opt/claude-workflows` is `dr-xr-xr-x root root` and has no `docs`.
- `devcontainer-config/install.sh:146` lists `(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`, so a bare-host install omits `docs/` too.
- The skill directory lists of the branch and the installed tree are identical.
- The symlink itself is owned by node. The doc's "which is root-owned" describes the target.

**Evidence:** `devcontainer-config/install.sh:146`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: the link itself is owned by the session user

---

## Claim 10: Decision 022 and Gate 1h: "had the same fault", "fell back to the branch's copy and said so, but had no order and no skip"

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
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 11: "`code-review` Step 3.5 already runs the installed override-log script"

**Location:** `RD:49`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the instruction text; does not establish that every run obeys it.

`CR:195`: "get the candidates from the installed copy, `python3 ~/.claude/scripts/override-log-prefilter.py` … never the reviewed branch's own `scripts/` copy".

**Evidence:** `CR:193-203`
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 12: the design table and its reading of H1, H2, S3 and criterion 3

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "every skill has an installed copy" is true today, not by construction: a critic added to main has none until the next release

---

## Claim 13: "a branch that adds a new critic is reviewed by that critic as the branch wrote it"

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
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** none

---

## Claim 14: The other residual-risk sentences, including "no script reads that line"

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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1: "nothing enforces the line"

---

## Claim 15: "four of the five dispatch steps link it, and the fifth … says "installed" and follows Stage 1's steps"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:64`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the steps that hand over a skill file; does not establish that an orchestrator repeats the own-files clause at Stage 2.5, where it arrives only through "same mechanics".

- The links are at CR:489, CR:919, DR:194 and DR:261.
- CR:1076-1077 reads "same mechanics as a Stage-1 replicate: give it the installed `code-fact-check` skill file by path".
- Chain mode is not a sixth step. It dispatches "exactly as documented in [Stage 2: Critic Agents]" (CR:887-889).

**Evidence:** `skills/code-review/SKILL.md:887-889`, `skills/code-review/SKILL.md:1076-1077`, `skills/draft-review/SKILL.md:192-198`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: the fifth step gets the own-files clause only by reference to Stage 1

---

## Claim 16: "Uses that mean the working copy on purpose" table

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:70-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the generator, the runner list, the ai-personas-critique and self-eval runners and self-eval's target rule; does not establish by execution that report generation still works, and not every bats suite was opened.

- `test/skills/generate-reports.bash:146` has `SKILL_FILE="$SCRIPT_DIR/../../skills/${SKILL}/SKILL.md"`, passed at `:272` as `--system-prompt-file`.
- There are 23 runners, none for the two changed skills.
- The ai-personas-critique runner sets `PERSONAS_CATALOG="$REPO_ROOT/skills/ai-personas-critique/personas.md"`.
- The self-eval runner copies synthetic sibling skills, not the changed ones.
- `skills/self-eval/SKILL.md:35` says "look in `skills/` first, then `workflows/`".

**Evidence:** `test/skills/generate-reports.bash:146`, `test/skills/generate-reports.bash:272`, `skills/self-eval/SKILL.md:30-35`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 17: the search section, "No other text sends a reviewer to a checkout's skill file", and its five items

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 18: Loops that read `code-review` as a file (nine of the 151) "are told to run `/code-review` by the loop prompt already"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:86`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers whether the recorded prompts of those nine contain `/code-review`; does not establish what the prompt achieves going forward.

- The count of nine is right, and today's prompt says it (`scripts/build-loop.sh:2478`: "is a run of the code-review skill (/code-review)").
- Only five of the nine loops had that text in their prompt (E10). The other four did not, and those four are exactly the ones that named a worktree's copy.
- The precise version is "the prompt now tells loops this; four of the nine predate it, and they are the four that named the worktree's copy". That supports the doc's point more strongly than the current text.

**Evidence:** `S/late.out`, `scripts/build-loop.sh:2478`
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** none

---

## Claim 19: Failure-pattern and prior-study references (FP-066, FP-067; "third item"; 126)

**Location:** `RD:5`, `RD:18`, `RD:90-91`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited entries; does not check that no other failure pattern is relevant.

`docs/failure-patterns.md:209-210` reads "repo-skills-never-registered-in-any-container-session" and "builtin-name-collision-disguises-missing-skill". The write-guard study's item 3 (`:298`) says "126 recorded briefs in 30 days named a worktree's".

**Evidence:** `docs/failure-patterns.md:209-210`, `docs/working/research-2026-12-23-write-guard-write-detection.md:298`
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 20: "With the old skill text put back, all five fail, and 27 single changes … (13 in code-review, 14 in draft-review) each fail at least one"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 21: The count recipe runs, and its output supports the reading steps

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:108-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a run today and every field the reading steps use; does not establish the regex against a future transcript format, or that a load came before the brief (the flag says only that one occurred).

- E4 exits 0 with `{'other': 6, 'installed': 1599, 'worktree': 126}`.
- It then prints 13 lines, each with start time, loaded or not loaded, and path. Nine are loaded and four are not.
- The "loaded" regex agrees with full JSON parsing on all 156 reviewer-dispatching transcripts (E10).
- The recipe does not print the 141 denominator. The step needs only that no "loaded" line appears.

**Evidence:** `S/recipe.out`, `S/late.out`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: does not establish the regex against the format in a month

---

## Claim 22: The rule's paths and folder list: own files come from "the installed ones, under `$HOME/.claude/`"; `docs/` files are the project's

**Location:** `skills/code-review/SKILL.md:41-48`, `skills/draft-review/SKILL.md:34-41`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every file path named by the 13 reviewer skills; does not establish that every `docs/` citation exists in another project (code-fact-check and security-reviewer cite `docs/working/fn-trace-skill-levers-2026-08-21.md`, a claude-workflows file).

- The 13 skills name own files only as `references/`, `personas.md`, `patterns/`, `guides/` and `workflows/`. The rest are `docs/`.
- One file of each kind was checked, and each exists under `/home/node/.claude/`.

(paraphrased — no quote available because the evidence is a grep over 13 files)

**Evidence:** `skills/ai-personas-critique/SKILL.md:58`, `skills/fact-check/SKILL.md:327`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: does not cover code-review's own `scripts/` reference, which has its own rule in Step 3.5

---

## Claim 23: links to `#which-copy-an-agent-follows` resolve, and the rule agrees with the other instructions in the same skill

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: `chat-synthesis.md` has no place for the line

---

## Claim 24: The `Skill file:` line leaves the rubric grammar intact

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
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** none

---

## Claim 25: Test-file comments ("Nine build loops …", "on one line", "Two dispatch steps per skill … each linking the rule")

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 26: Commit messages 325e6608, 8235ea29 and 9b3ee059

**Location:** `325e6608`, `8235ea29`, `9b3ee059`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each message against its own tree; does not establish that earlier wording still stands (each commit supersedes the one before).

- 325e6608: the counts match Claims 1-3, and its rule has the linked-files and no-installed-copy text.
- 8235ea29: its rule has "in claude-workflows only, the checkout's" and "skip that skill and name the gap". Both rubric formats carry `Skill file:`.
- 9b3ee059: the clause it replaced read "files the skill links to or names come from the installed copy too". The new clause lists the folders, adds `workflows/` and excepts `docs/`. DR:387 is the new chat-format line.

**Evidence:** `skills/code-review/SKILL.md:41-58`, `skills/draft-review/SKILL.md:387`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

---

## Claim 27: Commit messages 175b3e74 ("0 red, 8 amber fixed") and 2ba463f6 ("Six new ambers, no reds; all fixed in the commit before this one")

**Location:** `175b3e74`, `2ba463f6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rubric's rows and commit order; does not establish the number of agents actually started.

- The rubric has A1-A8 fixed in 8235ea29 and A9-A14 fixed in 9b3ee059, with no red rows.
- 9b3ee059 is the parent of 2ba463f6.
- The rubric has `Fact-check runs: 1, 3` and states the skipped submitted-claims stage.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-review-briefs-installed-skills.md`
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

---

## Submitted Claims

## Claim 28: "In this container the installed skill, pattern, guide and workflow paths resolve to root-owned directories."

**Submitted by:** security-reviewer
**Location:** `/home/node/.claude/{skills,patterns,guides,workflows}`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the current resolution target, owner and mode of the four paths, plus the owner and writability of everything under them; does not establish that the paths themselves are tamper-proof (the four symlinks and their parent directory belong to `node`, the user agents run as), that the installed content is correct or current, or that other hosts or containers are set up the same way.

Each path is a symlink into `/opt/claude-workflows/`. The captured `stat` output shows, for `skills`:

```
# ownership.log
node:node 777 /home/node/.claude/skills
root:root 555 /opt/claude-workflows/skills
non-root entries: 0; writable by node: 0
```

The other three paths give the same owners, modes and zero counts. The parents are `root:root 755 /opt` and `root:root 555 /opt/claude-workflows`.

The links sit in `node:node 755 /home/node/.claude`. By ordinary directory permissions, `node` could therefore repoint a link, though not edit the files behind it. This is inferred from the modes; I did not try it.

**Provenance:**
- Command: for each path, `readlink -f`, `stat -c '%U:%G %a %n'`, `timeout 60 find -L <path>/ ! -user root | wc -l` and `timeout 60 find -L <path>/ -writable | wc -l`
- Cwd: `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3`
- Exit: 0
- Time: 2026-12-24T08:09:39Z. This is container state and is true as of then.

**Evidence:** `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3/ownership.log`

---

## Claim 29: "The suite passes on this HEAD. It fails when the submitted-claims dispatch loses 'installed', or when code-review's rule loses 'the branch could have edited it'."

**Submitted by:** security-reviewer
**Location:** `test/skills/subagent-context-delivery.bats:63-145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this one bats file at 2ba463f6 and those two exact deletions in `skills/code-review/SKILL.md`, each applied alone; does not establish that rewordings which keep the phrases but change the meaning are caught, that the same deletions in `skills/draft-review/SKILL.md` were tried, that other suites pass, that uncommitted edits in the worktree pass, or that agents obey the text.

All three parts hold, so the claim is not split. The worktree's HEAD was 2ba463f6 when checked. I ran the suite on `git archive` exports of that commit, not on the working copy.

| Tree | Result | Exit |
|---|---|---|
| Unmodified (`export`) | `1..9`, all ok | 0 |
| `mA`: "installed" removed at `skills/code-review/SKILL.md:1077` | only test 9 fails | 1 |
| `mB`: "the branch could have edited it" removed at `skills/code-review/SKILL.md:56` | only test 6 fails | 1 |

Each mutation made exactly one replacement, confirmed by `diff`.

`mA` trips this assertion:

```bash
# test/skills/subagent-context-delivery.bats:141-142
  tr -s '[:space:]' ' ' < "$ROOT/skills/code-review/SKILL.md" | grep -q 'give it the installed `code-fact-check` skill file by path' \
    || { echo "code-review: the submitted-claims dispatch does not say installed"; return 1; }
```
(excerpt ends :142; the enclosing test ends at :143 — read)

`mB` trips the check for this required phrase, and the log says ``skills/code-review/SKILL.md: rule lacks: `; the branch could have edited it` ``:

```bash
# test/skills/subagent-context-delivery.bats:105-106
      '`; the branch could have edited it`'; do
      [[ "$rule" == *"$want"* ]] || { echo "$p: rule lacks: $want"; echo "rule: $rule"; return 1; }
```
(excerpt ends :106; the enclosing test continues to :109 — read)

Location note: the file has 143 lines, so the cited range `63-145` runs two lines past its end. This does not affect the verdict.

**Provenance:**
- Command (all three runs): `timeout 100 bats test/skills/subagent-context-delivery.bats`
- Cwd: `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3/export`, then `.../sub3/mA`, then `.../sub3/mB`
- Exit: 0, 1, 1
- Time: 2026-12-24T08:09:35Z, 08:09:37Z, 08:09:38Z

**Evidence:** `test/skills/subagent-context-delivery.bats:63-143`, `skills/code-review/SKILL.md:41-57`, `skills/code-review/SKILL.md:1077`, and these logs:
- `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3/run-export.log`
- `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3/run-mA.log`
- `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3/run-mB.log`

---

## Claims Requiring Attention

All four are in `docs/working/research-2026-12-23-review-briefs-installed-skills.md`; none is in skill text or tests.

- **Claim 5** (:27): the loop prompt "does name" `rubric.md`, but only 3 of the 13 loops' prompts did.
- **Claim 8** (:33): 3 agents, not 4, opened a checkout's `references/` file (4 opens).
- **Claim 13** (:61): a newly added critic does not run by default (fixed list, `--include` only), so the risk holds only when it is included.
- **Claim 18** (:86): four of the nine loops that read `code-review` as a file predate the prompt's `/code-review` text, and they are the four that named the worktree's copy.

## Escalations

None. (Each replicate wrote "nothing blocking".)

## Verdict stability

27 clusters. Reporting replicates agreed on 23. Disagreed on 4: claims 5, 8 and 18 (r2 Mostly accurate, others Verified) and claim 13 (r3 Mostly accurate, others Verified). Agreement rate: 23/27, 85.2%.
