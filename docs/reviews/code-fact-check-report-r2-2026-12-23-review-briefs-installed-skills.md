Commit: 2ba463f6

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-review-briefs-installed-skills
**Scope:** main...HEAD on fix/review-briefs-installed-skills (docs/reviews/ files used only as evidence)
**Checked:** 2026-12-24
**Total claims checked:** 23
**Summary:** 20 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`, and there is no new fabrication to log.

**Abbreviations**
- RD = `docs/working/research-2026-12-23-review-briefs-installed-skills.md`
- CR = `skills/code-review/SKILL.md`
- DR = `skills/draft-review/SKILL.md`
- BATS = `test/skills/subagent-context-delivery.bats`
- S = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/f3-r2`, the working directory and the home of the captured output. The count scripts there are copies.

**Execution records** (UTC, 2026-12-24; "~" marks a time inferred from neighbouring stamps)

| ID | Command, run in S unless noted | Exit | Time | Output |
|---|---|---|---|---|
| E1 | `python3 -I count.py` | output complete; exit line not viewed | 07:59:12 | `S/count.out` |
| E2 | `python3 cause2.py` | 0 | ~07:59 | `S/cause2.out` |
| E3 | `python3 follow.py` | 0 | ~07:59 | `S/follow.out` |
| E4 | `bash recipe.sh` (the RD recipe, extracted verbatim) | 0 | 07:59:50 | `S/recipe.out` |
| E5 | `bats test/skills/subagent-context-delivery.bats` in `S/new` (branch copy) | 0 | 08:01:26 | `S/t-new.out` |
| E6 | same command in `S/old` (skills/ from main, the branch's test/) | 1, expected | 08:01:28 | `S/t-old.out` |
| E7 | `python3 ../m.py` in `S/new` | 0 | 08:01:29 | `S/mut.out` |
| E8 | `bats test/skills/code-review-context-delivery.bats` in `S/new` | 0 | 08:02:06 | `S/t-ctx.out` |
| E9 | `rubric_parse` on this review's rubric, without and with a `Skill file:` line | 0 | 08:03:00 | `S/parse.out` |
| E10 | `python3 late.py` (prompt text and regex check for each loop) | not captured (piped) | ~08:02 | `S/late.out` |

E1-E4 and E10 read `~/.claude/projects`, which grows. Their results hold as of the times shown.

Two supporting probes have no captured output file. They are `S/ord.py` (event order per transcript) and `S/fol2.py` (distinct agents). Rerun them to reproduce.

---

## Claim 1: "2,174 dispatches"; 1,586 installed / 126 worktree / 6 relative

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:10-16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and the first-named-file rule; does not establish that each agent opened the file its brief named.

E1 now prints 2,187 dispatches and `{'installed': 1599, 'worktree': 126, 'relative': 6}`. The growth is 13 dispatches, all installed, which fits normal drift.

**Evidence:** `S/count.out`, `S/recipe.out`

---

## Claim 2: 13 transcripts, each a build loop, none mixed; the 126 match the write-guard study

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers transcript count, type and mixing; does not establish that the two studies counted the same briefs independently.

- E2 lists 13 worktree transcripts, all under `loop`.
- `ord.py` found 156 reviewer-dispatching transcripts, 0 of which mix installed and worktree.
- The study says "126 recorded review briefs in 30 days" in substance at `docs/working/research-2026-12-23-write-guard-write-detection.md:215` and `:298` (paraphrased — no quote available because the two lines word it differently).

**Evidence:** `S/cause2.out`, `docs/working/research-2026-12-23-write-guard-write-detection.md:215`

---

## Claim 3: Nine of 13 had loaded `code-review`; four never did and read the checkout's file; 4 of 10; 131 + 9 + 1 of 141; "151 loops"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:19-21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts, load-before-first-brief order and the wording in force; does not establish why a loop chose a path.

- E2 now shows 142 loops that loaded the skill (66+4+67+5), nine of them naming a worktree's copy. That is one more than the doc's 141.
- It shows 10 loops that did not load it, four of them naming a worktree's copy.
- In all nine, the Skill call comes before the first worktree brief, and the recorded base directory is `/home/node/.claude/skills/code-review`.
- The other four each opened the checkout's `SKILL.md`: two with Read, two through Bash.
- "Under the same text" holds. Main carried both old phrases at each date sampled (2026-11-25, 12-01, 12-15, 12-22).

**Evidence:** `S/cause2.out`, `S/late.out`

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

---

## Claim 6: 12 branches; two changed `code-review`; "no merge found changed a fact-check or critic skill file"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each branch's merge into main against its first parent; does not establish what a branch held mid-review or whether its base was newer than the installed release (the doc says so).

- All 12 merges were found by name.
- Only `9e746c8f` and `411fa72c` touch `skills/code-review/`, each changing `SKILL.md` and `references/rubric.md`.
- Two others touch only `skills/dev-cycle/SKILL.md`.
- Two loops served `dev-cycle-one-decision-entries`.

(paraphrased — no quote available because the evidence is `git diff --name-only` output over 12 merges)

**Evidence:** `9e746c8f`, `411fa72c`, `8a9f9a84`, `e4977f85`

---

## Claim 7a: Of 1,565 agents given an installed file, 11 opened the checkout's `patterns/orchestrated-review.md`, and 61 opened a checkout's `SKILL.md`

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Read-tool opens only; does not establish opens through Bash or the purpose of any open.

E3 gives 1,578 agents (it was 1,565), 11 and 61. Each is counted once per agent.

**Evidence:** `S/follow.out`

---

## Claim 7b: "and 4 a file under its `references/`"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:33`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the number of distinct agents; does not establish why they opened the files.

The sentence counts agents, but 4 is a sum of agent-and-file pairs: rubric 2, override-log 1, reader-brief 1. A distinct-agent count gives 3, because one agent opened two files. The precise version is "3 a file under its `references/` (4 opens)". The point it supports is unaffected.

**Evidence:** `S/follow.out`, `S/fol2.py`

---

## Claim 8: The installed copy has no `docs/`; `~/.claude/skills` links to a root-owned tree; `../../patterns/` resolves; every skill has an installed copy in this container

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

---

## Claim 9: Gate 1h: same fault in decision 022, "read the installed copy and warned"; "had no order and no skip"; now retired

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:48`, `:61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fallback block at 2112dcb1 and 6b7b2ebd; does not establish later variants before its removal.

At 2112dcb1, `scripts/self-improvement.sh:1277-1280` reads:

```bash
if [ ! -r "$CR_SKILL" ]; then
    CR_SKILL="skills/code-review/SKILL.md"
    echo "    NOTE: baked review skill not found; falling back to the branch copy (untrusted)."
fi
```

There is one fallback and no skip. The script no longer exists in the branch. Decision 022 lines 65-68 say the same.

**Evidence:** `docs/decisions/022-claude-workflows-payload-in-cc-isolated.md:65-68`, `scripts/self-improvement.sh:1276-1280` (2112dcb1)

---

## Claim 10: Step 3.5 "already runs the installed override-log script, never the reviewed branch's own copy"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:49`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the instruction text; does not establish that every run obeys it.

CR:195 says "get the candidates from the installed copy, `python3 ~/.claude/scripts/override-log-prefilter.py …`" and "never the reviewed branch's own `scripts/` copy".

**Evidence:** `skills/code-review/SKILL.md:195`

---

## Claim 11: Design table and paragraph against H1, H2, S3 and criterion 3; residual-risk sentences; "no script reads that line"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:53-61`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the paraphrases and the fallback order's consequences; does not establish that the chosen option is best, or that "the rubric says so" is more than an instruction to the orchestrator.

- H1 says "runs from a copy that change cannot edit". H2 says "refuses and names what went unenforced". S3 says "Reuse the existing reviewed mechanism … before adding a second".
- Criterion 3 says "Neither H2 … nor use on a host without the installed skills is broken".
- The stated order matches CR:50-53.
- Each residual case follows from that order: a new critic, no installed skills, or a skill loaded from the reviewed repo.
- No file under `scripts/` or `hooks/` contains `Skill file:` (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `docs/constraints.md`, `skills/code-review/SKILL.md:50-58`, `docs/working/briefs/2026-12-23-review-briefs-installed-skills.md`

---

## Claim 12: "four of the five dispatch steps link it, and the fifth … says "installed" and follows Stage 1's steps"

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

---

## Claim 13: "Uses that mean the working copy on purpose" table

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

---

## Claim 14: Search items 1-4 and "No other text sends a reviewer to a checkout's skill file"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:80-85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quotations and a grep of the five named folders for skill paths and "installed" wording; does not exclude differently phrased text.

- `skills/pr-prep/SKILL.md:19-21` has "the installed copy at `~/.claude/workflows/pr-prep.md`, or this repo's own file when working inside claude-workflows". The other routers match.
- `workflows/pr-prep.md:233` has "is the same file".
- `scripts/build-loop.sh:2478` starts "Each review pass of that loop".
- `chat-synthesis.md` contains neither "skill file" nor "installed".

**Evidence:** `workflows/pr-prep.md:233`, `skills/pr-prep/SKILL.md:19-21`, `scripts/build-loop.sh:2478`

---

## Claim 15: Loops that read `code-review` as a file (nine of the 151) "are told to run `/code-review` by the loop prompt already"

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

---

## Claim 16: Gotchas and the draft failure-pattern entry

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:88-97`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what FP-066 and FP-067 say and that the draft's categories exist; does not establish the entry's eventual number.

- FP-066 is `repo-skills-never-registered-in-any-container-session`. FP-067 is `builtin-name-collision-disguises-missing-skill`.
- `boundary-too-wide` and `fix-the-path` are both in the vocabulary tables.

**Evidence:** `docs/failure-patterns.md:64`, `docs/failure-patterns.md:97`, `docs/failure-patterns.md:209-210`

---

## Claim 17: "With the old skill text put back, all five fail, and 27 single changes … (13 in code-review, 14 in draft-review) each fail at least one"

**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the author's 27 mutations and the old text; does not establish that other rewordings are caught.

- On the branch, 9 of 9 cases pass (E5).
- With main's `skills/`, cases 5-9 fail and 1-4 pass (E6).
- The mutation run gives 13 + 14 changes and "survived 0" (E7).

**Evidence:** `S/t-new.out`, `S/t-old.out`, `S/mut.out`

---

## Claim 18: The count recipe runs, and its output supports the reading steps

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

---

## Claim 19: The rule's paths and folder list: own files come from "the installed ones, under `$HOME/.claude/`"; `docs/` files are the project's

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

---

## Claim 20: The links resolve, and the rule agrees with the rest of each skill, including the no-installed-copy case

**Location:** `skills/code-review/SKILL.md:36-58`, `skills/draft-review/SKILL.md:32-50`, `skills/code-review/references/rubric.md:61-64`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers anchors, the missing-skill rule, plan step, dispatch and paste steps, rubric placement and the parser; does not establish that `chat-synthesis.md` shows the line (it does not, as the research doc discloses).

- Each skill has one matching heading. CR has 5 in-page links, DR has 7, and `rubric.md`'s `../SKILL.md#…` link resolves.
- The clause given to agents says "come from that same copy", so it stays true for a fallback file.
- `rubric.md:63` says "above any Carried forward table", which settles the order against that table's own "directly under the status line".
- Adding a `Skill file:` line under Scope leaves `rubric_parse` output byte-identical (E9).
- `code-review-context-delivery.bats` passes 13 of 13 (E8).

**Evidence:** `S/parse.out`, `S/t-ctx.out`, `skills/code-review/references/rubric.md:61-64`

---

## Claim 21: Test comments: "Nine build loops whose session had loaded the installed code-review skill …"; "Two dispatch steps per skill (fact-check, critics), each linking the rule"

**Location:** `test/skills/subagent-context-delivery.bats:63-72`, `:135`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the comments; does not establish that the pins would catch a new, unlisted dispatch step (the research doc says "known steps only").

The nine are confirmed in Claim 3. The case under the second comment asserts exactly 2 per skill and passes. The third code-review step is checked separately after the loop.

**Evidence:** `S/cause2.out`, `S/t-new.out`

---

## Claim 22: Commit messages 325e6608, 8235ea29 and 9b3ee059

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

---

## Claim 23: Commit messages 175b3e74 ("0 red, 8 amber fixed") and 2ba463f6 ("Six new ambers, no reds; all fixed in the commit before this one")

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

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:27`): only 3 of the 13 loops' prompts named `rubric.md`; say "now names".
- **Claim 7b** (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:33`): 3 agents, not 4, opened a checkout's `references/` file (4 opens).
- **Claim 15** (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:86`): four of the nine file-reading loops predate the `/code-review` prompt text, and they are the four that named the worktree's copy.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a full code fact-check report, structured per the code-fact-check skill, returned as your final message.
- **Answered:** yes. All items in the brief were checked.
- **Out of scope:** the full test suite (already running elsewhere), live report generation, and docs/reviews/ files other than as evidence.
- **Escalate:** nothing blocking. The three imprecise statements are all in the research doc; no skill text or test comment needs a correction.
