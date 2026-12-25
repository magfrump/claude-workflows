Commit: 6fd504cc

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-slim-global (`feat/slim-global-instructions`)
**Scope:** `git diff main...HEAD` without `docs/reviews/`; the old global file is read at b73ac8a7
**Checked:** 2026-12-25
**Total claims checked:** 26
**Summary:** 14 verified, 7 mostly accurate, 1 stale, 1 incorrect, 3 unverifiable

HEAD is 6fd504cc and the tree is clean. Short names: "map" = `docs/working/rule-map-2026-12-25-slim-global-instructions.md`; "global" = `global-instructions/CLAUDE.md`; "old" = the same file at b73ac8a7. Log paths are below `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/f/r3/`.

**Main result:** I walked the old file rule by rule. No approval, stop, debugging or question-entry rule is lost without disclosure. One disclosed change is described wrongly (Claim 7b).

---

## Claim 1: owner.md's pointers to the moved question rules

**Location:** `docs/audiences/owner.md:38`, `:52-53`, `:265-266`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three rewritten pointers; does not establish the profile's other citations (see Claim 2).

The guide holds each named rule: "**Answering costs one line.**", "**The options table is the format, not a suggestion**" and "**Never close an entry by inference when its own closure criterion names an observation.**" (`guides/owner-questions.md:30-51`). "Gloss every reference" is at `global-instructions/CLAUDE.md:119`.

**Evidence:** `guides/owner-questions.md:30-51`, `global-instructions/CLAUDE.md:119`

---

## Claim 2: "a "yes" taken as an option (`skills/dev-cycle/SKILL.md:876-880`)"

**Location:** `docs/audiences/owner.md:264-265`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers this line reference only. It predates the branch, whose SKILL.md edits add and remove six lines each, but the branch edits this same sentence.

Lines 876-880 are now about re-dispatch: "the brief is still open and no subagent of this session runs it, step 10 re-dispatches it". The rule is at `skills/dev-cycle/SKILL.md:1442`: `never inferred from "yes" or from which entry is`.

**Evidence:** `skills/dev-cycle/SKILL.md:870-884`, `:1442`

---

## Claim 3: row 98, "cut from 39 KB to under 13 KB"

**Location:** `docs/decisions/log.md:121`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the size figure; does not cover the rest of the row (Claim 4).

The file is now 13,073 bytes, and the old one was 39,237. "39 KB" is a decimal figure, and in decimal the new file is over 13 KB. The claim was true at 24b8a144 (12,600 bytes), before the review fixes. The map says "about 13 KB", which is right. Precise version: "to about 13 KB". (Paraphrased, no quote available because these are `wc -c` and `git cat-file -s` results.)

**Evidence:** `global-instructions/CLAUDE.md`, `docs/decisions/log.md:121`

---

## Claim 4: the rest of row 98

**Location:** `docs/decisions/log.md:121`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers where text moved, the size test, the owner's 2026-12-09 idea and the baseline's coverage. Does not establish that AGENTS.md readers lack skill descriptions (Claim 14), or its "headings ... stay" wording (Claim 6).

The baseline ran three design fixtures and two negatives. Its doc says "`--safe-mode` loads no CLAUDE.md in either arm" (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:110`, `:138`). The idea was added in f1def267, dated 2026-12-09.

**Evidence:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:92-138`, `test/agents-gemini-sync.bats:135-137`

---

## Claim 5: roadmap additions

**Location:** `docs/roadmap.md:49-50`, `:142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that both Ideas to close exist and that the count is about right; does not establish the exact pattern behind "14 of 401".

Both Ideas exist (the second at `:526`). My pattern found 401 archived `you: judgment` entries, 13 of them with no options table. The author's "simple pattern" gives 14. (Paraphrased, no quote available because these are script counts.)

The unchanged lines just above (`:41-48`) now lag: "about 12.5 KB", "(4c6fcff7); its first review pass is running".

**Evidence:** `docs/roadmap.md:41-50`, `:142`, `:526`

---

## Claim 6: "It keeps the old section headings that other files point to by name"

**Location:** map `:5`; also row 98 and commit 24b8a144
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers headings named in tracked files outside `docs/working/` and `docs/reviews/`; does not cover other repos.

Every live pointer I found resolves. Two dropped headings are still named in historical text: "Returning to /active" (`docs/audiences/owner.md:18`, an evidence list) and "Autonomous Commit Format" (`docs/decisions/020-self-improvement-loop-dogfoods-repo-process.md:44`). `workflows/pr-prep.md:212` and `workflows/parallel-worktrees.md:37` name the format but not the heading. The content of both sections is still in `/away`, so nobody is sent to missing rules.

**Evidence:** `docs/audiences/owner.md:17-18`, `workflows/pr-prep.md:212`, `global-instructions/CLAUDE.md:99-111`

---

## Claim 7a: point 2, the old file implied making "a small edit without a workflow"

**Location:** map `:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers small edits only; questions are Claim 7b.

Old `:7`: "When facing non-trivial tasks, select the right workflow". Old `:26`: "Non-trivial feature or bug fix".

**Evidence:** old `:7`, `:26`

---

## Claim 7b: point 2, the old file implied "Answer a question directly"

**Location:** map `:19`; the sentence itself is at `global-instructions/CLAUDE.md:7`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the claim that the old file implied it, and how the new sentence reads next to the table. Does not establish how sessions will behave.

The old file sent several kinds of question to workflows:
- **Row 3:** "Should we use Postgres or DynamoDB for this?" (old `:23`)
- **Row 4:** "Why is latency spiking only on Tuesdays?" (old `:24`)
- **Row 8:** "Can we use WebSockets for real-time sync here?" (old `:28`)

The new table still does this for row 8 (`A feasibility question: "can this work?"`), row 12 (`"what should we work on next"`) and row 4 (`The goal is to explain`). The sentence above the table says "Answer a question directly", with no exception. Read cold, the two conflict.

The map's stated risk, "a session calls something small that isn't", misses this one: a session answers a design, "why" or "can this work" question without its workflow. That risk is larger because the row 3 and 4 keyword lists went too.

To fix it, either limit the sentence to questions no row matches, or have the map say this is a new rule and name that risk.

**Evidence:** old `:7`, `:23-28`; `global-instructions/CLAUDE.md:7`, `:17-18`, `:22`, `:26`

---

## Claim 8a: choice 1, what the old and new files say about pushing in /away

**Location:** map `:11`; commit 6fd504cc
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the account of both files; does not judge the interim.

The old /away list had commits, draft PRs and judgment calls (old `:217-221`), with no push. The sample line reads "I will commit and push autonomously after each completed step." (old `:190`). The new text is "push the branch you are working on (never the default branch)" (global `:103`). "Opening draft PRs" also implied a push. The commit message says "only implied", which fits.

**Evidence:** old `:190`, `:217-221`; global `:103`

---

## Claim 8b: "A repo's own rules still win, such as never pushing in this one"

**Location:** map `:11`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers tracked instruction files, constraints, settings, decisions, workflows, skills and guides. The owner's private memory does hold a never-push note.

I found no tracked "never push" rule for this repo (paraphrased, no quote available because the claim covers absence: no matching grep results). The closest is a delivery default in `workflows/pr-prep.md:22`: "**No → local merge (the default for solo, non-collaborative projects).** Nothing is pushed and no PR is opened." The global file says project files "supplement" it (`:3`), not that they win. Precise version: this repo's no-push practice comes from pr-prep's solo default and the owner's session memory, not from a rule in the repo.

**Evidence:** `workflows/pr-prep.md:20-26`, `global-instructions/CLAUDE.md:3`

---

## Claim 9: choice 2, build loops, the guide and the settings line

**Location:** map `:12`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the floor rule and that the proposed line parses. I did not run a full self-merge refused by that glob. A loop can land the guide only when its brief's `Paths:` line lists it.

The floor refuses instruction-file names: `INSTRUCTION_FILE='^(claude|agents?|gemini)...\.md$|^skill\.md$'` (`scripts/lib/dev-cycle-read.sh:681`). `truthrule` (`:1009-1019`) and `GATE_CODE` (`:1065`) don't match `guides/`. In a fixture repo, the proposed line gave `never workflows/ guides/owner-questions.md set`, with `policy self-merge set`.

Not mentioned in the map: the composition notes and plugin list became self-mergeable in the same way when they moved to `guides/`.

Command: `bash probe3.sh`, which runs `scripts/build-loop.sh --settings` in the fixture. Working directory `p3.Vwwcaz/`, exit 0, 2026-12-25T02:12:53-08:00.

**Evidence:** `probe3.log`, `scripts/lib/dev-cycle-read.sh:681-689`, `:1009-1019`, `:1065`, `:1090-1108`; `docs/dev-cycle.md:44-61`

---

## Claim 10: "Read these closely", points 1 and 3-9

**Location:** map `:18`, `:20-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what each point says about the old and new text; does not cover the predicted risks or the owner's habits.

- **Point 1:** rows 3, 4, 5, 9, 10 and 12 are exactly the ones that had "or keywords" lists. Q-456 was answered `[1]` on 2026-12-14 (commit a619bfa8c).
- **Point 3:** the table had seven skills, and `guides/skill-trigger-guide.md` describes all seven.
- **Point 4:** `questions.sh check` passed an entry with no options table: "structure valid, indexes current".
- **Point 6:** the approval items match the old list.
- **Points 5 and 7-9:** the quotations and descriptions match the text. (Paraphrased, no quote available because this compares many lines.)

Command for point 4: `bash probe3.sh`, which runs `scripts/questions.sh check`. Working directory `p3.Vwwcaz/`, check exit 0, 2026-12-25T02:12:53-08:00.

**Evidence:** `probe3.log`; old `:22-32`, `:99-113`, `:142-144`, `:165`, `:223-225`, `:324-331`; `docs/working/questions-archive.md:14427-14429`

---

## Claim 11: the five "Smaller changes of meaning"

**Location:** map `:30-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the five bullets; completeness is Claim 12.

The hook is still wired (`hooks/wiring.json:60`). The sandbox map says "`sed` removed from allowlist" and carries `deny-prefix: sed`, while the old file's allowlist sentence named only `sed -n` (old `:324`). The other three match old `:44`, `:73` and `:95-96`.

**Evidence:** `hooks/wiring.json:55-67`, `guides/sandbox-tool-map.md`, old `:44`, `:73`, `:95-96`, `:324`

---

## Claim 12: "this lists the old file's rules and where each one went"

**Location:** map `:3`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers my rule-by-rule walk of old `:1-333`; does not establish that another reader would call every shortened phrase equivalent.

What isn't disclosed, or is disclosed wrongly:
- **Material:** the question-shaped rows (Claim 7b).
- **Useful for choice 2:** the other two guides that received text can now self-merge too (Claim 9).
- **Trivial:** the Tools section lost the pointer to `test/generate-reports.bats` and the reason for the `git commit -F` rule (old `:328-329`). Both are still in `guides/sandbox-tool-map.md`.

**Evidence:** old `:1-333`; `global-instructions/CLAUDE.md:1-144`; `guides/sandbox-tool-map.md`

---

## Claim 13a: "two notes from the decision tree joined it"

**Location:** map `:48`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count of additions to the composition section.

Two bullets joined ("Inside Divergent Design" and "RPI → its own verify step"), plus one sentence from old row 3, "This is the most common composition." The "Don't confuse this with task-decomposition" sentence was dropped, but the guide's comparison table covers it.

**Evidence:** `guides/workflow-selection.md:84-116`, old `:23`, `:26`, `:115-127`

---

## Claim 13b: the rest of the "Every section" table

**Location:** map `:40-61`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every other row, its line numbers and the places it names. "Kept" means the rule survives, not its reasons.

- All 12 tree rows are present, in order. Rows 2, 4, 5 and 9 also keep short notes in place, which the table doesn't mention.
- "Gloss every reference" is byte-identical to the old text.
- Row 66 and `guides/skill-creation.md:87-91` explain the routers.
- `guides/debugging-examples.md` includes a good/bad hypothesis pair.
- `workflows/parallel-worktrees.md:56-62` has the merge steps.
- The harness guide has all three script commands.
- The scaffolding audit does call the "1-2 hours" rule obsolete (`docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:12`, `:47`).

(Paraphrased, no quote available because the evidence spans many files.)

**Evidence:** the files named above; old `:7-333`

---

## Claim 14: AGENTS.md and GEMINI.md readers "have no skill descriptions or hooks"

**Location:** map `:68`; row 98; `scripts/health-check.sh:1229-1230`
**Type:** Architectural
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the capability claim about other tools. The two files' trigger edits themselves are confirmed in Claim 15.

This is about what other agent tools load, which nothing in the repo shows. It would need those tools' current docs.

**Evidence:** `README.md:134`

---

## Claim 15: "Other files changed"

**Location:** map `:65-75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers completeness against `git diff --stat` and each description; health-check behaviour is Claim 20.

Every changed file outside `docs/reviews/` is listed, apart from the map and the global file, which are its subject. The descriptions match the hunks. (Paraphrased, no quote available because the claim is about the file list.)

**Evidence:** `git diff --stat main...HEAD -- . ':!docs/reviews'`

---

## Claim 16: "If it goes badly", when a change or revert reaches sessions

**Location:** map `:79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the delivery path; I did not run an install.

`devcontainer-config/install.sh:146`: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`. Its comment at `:126-127` says these are "baked into the image". Guides ship in the same payload, so the new pointers and their targets arrive together.

**Evidence:** `devcontainer-config/install.sh:125-146`, `README.md:124`

---

## Claim 17: every path, skill and script the global file names exists and says what is claimed

**Location:** `global-instructions/CLAUDE.md:3-144`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers local paths, workflows, routers and guide contents; does not cover plugin installs or the conflict in Claim 7b.

All seven guides, all nine workflows and their same-named skills exist. (Paraphrased, no quote available because this is an existence check.)

Cold read (item 7): the only real conflict is Claim 7b. One smaller tension is carried over from the old file. Batch fan-out says to "group items that share files or state", then says shared files mean "it is one task (row 6 or 7)". The first is about some items and the second about all of them.

**Evidence:** `global-instructions/CLAUDE.md:7`, `:41-43`; `probe1.sh`

---

## Claim 18: owner-questions.md, "moved from there on 2026-12-25, unchanged except that a phrase ... is gone and another is reworded"

**Location:** `guides/owner-questions.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a line-by-line diff against old `:237-289`. The code fence also gained a `text` tag, which changes no rule.

The diff shows only the removed "which is also why the whole pattern is here" phrase, "bar above" reworded to name the "/away" section, the fence tag, and the Gloss bullet, whose absence the header states.

**Evidence:** `guides/owner-questions.md:3-57`, old `:237-289`

---

## Claim 19: the other changed guides, workflows and the interview README

**Location:** `guides/README.md:35-37`, `guides/cross-project-setup.md:7-9`, `guides/skill-creation.md:45-49`, `guides/skill-trigger-guide.md:119-130`, `guides/workflow-selection.md:44`, `:101-116`, `workflows/codebase-onboarding.md:360`, `workflows/divergent-design.md:301`, `profiles/interview/README.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers cross-references, the table format and moved text; does not establish that `claude plugin install` works in the sandbox (carried over, not run).

Named targets exist. The skill-creation example matches the new two-column table. "Most workflows have a "When to pivot" section" holds: `branch-strategy`, `pr-prep`, `review-fix-loop` and `task-decomposition` don't, and the other six do. (Paraphrased, no quote available because this is a file-list check.)

**Evidence:** `probe1.sh`, the files above

---

## Claim 20a: check 13 warns about skills only the global file names, not the reverse, which "would warn on every run"

**Location:** `scripts/health-check.sh:1227-1240`; map `:70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the real function on a fixture and on this tree, with stubbed print and skill-listing helpers; not the whole health check.

- **Fixture:** the new code warns for `only-global` against both siblings and never mentions `only-sibling`. Main's version warns both ways.
- **This tree:** the new code reports no divergence. Main's version prints two warnings naming 13 skills.

Command: `timeout 100 bash ./gate13.sh`. Working directory `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/f/r3`, exit 0, 2026-12-25T02:15:31-08:00.

**Evidence:** `gate13.log`, `scripts/health-check.sh:1112-1250`

---

## Claim 20b: the new gate 13 bats test passes

**Location:** `test/scripts/health-check.bats:864-876`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only whether I saw the test pass. Its assertions match the behaviour in Claim 20a.

My run hit its 300 s timeout before either gate 13 test finished. Load average was about 37-46, with your suite running too. This is not a failure. Your full suite run should settle it.

Command: `timeout 300 bats -f "gate 13" test/scripts/health-check.bats`. Working directory: the worktree. Exit 124, started shortly after 2026-12-25T02:09:24-08:00.

**Evidence:** `probe2.log`

---

## Claim 21: dev-cycle and chat-synthesis pointers lead to the rules they name

**Location:** `skills/dev-cycle/SKILL.md:124-127`, `:134`, `:608-609`; `skills/code-review/references/chat-synthesis.md:78-80`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the changed pointers only.

The guide has the grammar, "**One judgment per entry.**", "Several terminal entries collect into a single paste" and the four routes. "plus `agent`" is right, because the guide has no such owner route.

**Evidence:** `guides/owner-questions.md:9-49`

---

## Claim 22: the size test and its comment ("grew by about 9 KB in two months")

**Location:** `test/agents-gemini-sync.bats:122-148`; map `:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the limit, the over-limit and missing-file cases, and the growth figure for 2026-09-11 to 2026-11-06.

All six tests pass. Git history shows 30,343 bytes on 2026-09-11 and 39,240 on 2026-11-06. (Paraphrased, no quote available because these are `git cat-file -s` results.)

Command: `timeout 300 bats test/agents-gemini-sync.bats`. Working directory: the worktree. Exit 0, 2026-12-25T02:09:24-08:00.

**Evidence:** `probe2.log`

---

## Claim 23: commit messages, "left out 12 changes of meaning. Four rules are restored"

**Location:** commit 6fd504cc
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two counts only. The rest of the message, and those of 4c6fcff7 and 24b8a144, match the diffs, apart from the headings wording (Claim 6).

The counts come from pass 1's reports, which I was told not to read. The diff from 4c6fcff7 does show restored rules: the tooling gate for direct calls, the full-review check, closing by inference, and "The user asks for".

**Evidence:** `git diff 4c6fcff7 6fd504cc -- global-instructions/CLAUDE.md`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7b** (map `:19`, `global-instructions/CLAUDE.md:7`): the old file did not imply "answer a question directly". It sent design, "why" and "can this work" questions to workflows, and the new table still does. Narrow the sentence, or correct the map and name the risk.

### Stale
- **Claim 2** (`docs/audiences/owner.md:265`): the "yes" rule is at `skills/dev-cycle/SKILL.md:1442`, not 876-880. Predates the branch.

### Mostly Accurate
- **Claim 3** (`docs/decisions/log.md:121`): "under 13 KB" should be "about 13 KB" (13,073 bytes).
- **Claim 6** (map `:5`): two dropped headings are still named in historical text; no live pointer breaks.
- **Claim 8b** (map `:11`): no tracked rule says never to push here.
- **Claim 12** (map `:3`): complete apart from Claim 7b, and choice 2 not saying that the other two guides can self-merge too.
- **Claim 13a** (map `:48`): two bullets and one sentence joined, not two notes.

### Unverifiable
- **Claim 14** (map `:68`): needs other agent tools' current docs.
- **Claim 20b** (`test/scripts/health-check.bats:864`): needs one completed run; mine timed out under load.
- **Claim 23** (commit 6fd504cc): needs pass 1's reports.

## Undisclosed rule changes
- **Question-shaped tasks:** the new sentence can override rows 3, 4, 8 and 12. The map lists it as something the old file already implied (Claim 7b).
- **No other old rule changed without disclosure**, apart from the trivial items in Claim 12.

## Goal-Alignment Note
- **Success criterion restated:** verdict every checkable claim in the map, row 98, the changed guides, comments and commit messages, and list any old rule whose change isn't disclosed.
- **Answered:** all seven items in the brief. Similar Verified claims are grouped.
- **Out of scope:** whether the cuts are wise, the two owner choices, and `docs/reviews/`. One search did print a few lines of the pass 1 tech-debt report (its D4 row and closing note); no verdict uses them.
- **Escalate:** Claim 7b before the owner reads the map, because it is the document they review from. Also confirm from your own suite run that the new gate 13 test passes.
- **Hallucination log:** I didn't read or update `docs/reviews/hallucination-patterns.md`, because the brief rules out that directory. No verdict here is an invented symbol, so nothing needs adding.
