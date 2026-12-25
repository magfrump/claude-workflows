Commit: 80541c27

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-slim-global (branch `feat/slim-global-instructions`)
**Scope:** `git diff main...HEAD`, leaving out `docs/reviews/` reports
**Checked:** 2026-12-25
**Total claims checked:** 24
**Summary:** 17 verified, 5 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

HEAD is 80541c27 as the brief expects. The tree was clean before and after my probes. `b73ac8a7:global-instructions/CLAUDE.md` is byte-identical to main's copy. No claim is a fabrication like those in `docs/reviews/hallucination-patterns.md`.

**Bottom line:** I found no old approval, stop or destructive-operation rule that is missing from both the new file and the map. The one Incorrect claim is in a commit message, not in the map. The map's errors are small, and none changes a choice the owner has to make.

**Executed-run provenance.** All commands ran 2026-12-25 with cwd `/workspace/.worktrees/wt-slim-global`. Logs are in `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/p3/r2/`.

| Tag | Command | Time (UTC) | Exit | Log |
|---|---|---|---|---|
| E1 | `timeout 300 bats` on `test/agents-gemini-sync.bats`, `test/sandbox-tool-map-drift.bats`, `test/skills/workflow-routers.bats` | 10:29:28 | 0 each | `bats.log` |
| E2 | `bash chk.sh` (moved-text diff, name resolution, gate 13, `questions.sh check` probe) | 10:31:20 | 0 | `chk.log` |
| E3 | `bash floor.sh` (`build-loop.sh --settings` on a temp repo with the proposed never line) | 10:31:24 | 0 | `floor.log` |
| E4 | `bash chk2.sh` (main's gate 13 on this tree, table counts, guides paste and index tests) | 10:31:58 | 0 | `chk2.log` |

---

## Claim 1: AGENTS.md and GEMINI.md carry "the same wider `pr-prep` and `code-review` trigger"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two changed lines in each file and that the files stay in sync; does not establish how other tools load skills.
**Legibility-target:** for-orchestrator-synthesis

Both now read "Use before merging a branch or opening a PR" (`AGENTS.md:13`) and "**A branch about to merge or become a PR**" (`AGENTS.md:30`). The sync test passes.

**Evidence:** `AGENTS.md:13`, `AGENTS.md:30`, `GEMINI.md:13`, `GEMINI.md:30`, E1

---

## Claim 2: The re-aimed pointers lead to the rule they name

**Location:** `skills/dev-cycle/SKILL.md:124`, `skills/dev-cycle/SKILL.md:134`, `skills/dev-cycle/SKILL.md:608`, `skills/code-review/references/chat-synthesis.md:79`, `docs/audiences/owner.md:38`, `docs/audiences/owner.md:52`, `docs/audiences/owner.md:265`, `workflows/divergent-design.md:301`, `workflows/codebase-onboarding.md:360`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every pointer this branch changed; does not cover `docs/audiences/owner.md:17-18`, which it left alone (Claim 4).
**Legibility-target:** for-orchestrator-synthesis

- The guide has each rule named: "**One judgment per entry.**" (`guides/owner-questions.md:49`), "Several terminal entries collect into a single paste" (`:39`), "**Answering costs one line.**" (`:42`), "**Never close an entry by inference" (`:51`) and the four `Needs:` routes (`:47`).
- "Gloss every reference" is still in the global file (`global-instructions/CLAUDE.md:119`), as dev-cycle and owner.md say.
- The new line reference `skills/dev-cycle/SKILL.md:1440-1443` lands on "A merge entry's answer counts only when the user's own message names its ID and an option".
- `chat-synthesis.md` uses two guide routes plus `agent`, as it says.

**Evidence:** `guides/owner-questions.md:39-51`, `skills/dev-cycle/SKILL.md:1440-1443`, `skills/code-review/references/chat-synthesis.md:76-96`

---

## Claim 3: Decision-log row 98, except its headings sentence

**Location:** `docs/decisions/log.md:121`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sizes, the three moves, the size test, the Q-456 account and the baseline-run account; does not cover "The headings that other files point to by name stay" (Claim 4), or whether dropping the text is wise.
**Legibility-target:** for-orchestrator-synthesis

- Sizes: 39,237 bytes to 13,176.
- Baseline run: three routed decisions (dd1-dd3) and two negatives (dd4, dd5). It never loaded this file: "`--safe-mode` loads no CLAUDE.md in either arm" (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:110`).
- Q-456 was answered [1], "Measure first" (`docs/working/questions-archive.md:14429`), and is indexed 2026-12-14.
- The size test passes at the limit, and fails above it and on a missing file.

**Evidence:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:66-110`, `docs/working/questions-archive.md:14427-14446`, E1

---

## Claim 4: "The headings that other files point to by name stay" (row 98); "every old section heading that a live pointer in another file names" (map); "Headings are kept" (24b8a144)

**Location:** `docs/decisions/log.md:121`, `docs/working/rule-map-2026-12-25-slim-global-instructions.md:5`, commit 24b8a144
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers headings named outside `docs/reviews/`, `docs/working/`, `archive/` and `runs/`; does not cover dated records in those folders.
**Legibility-target:** for-author

- Seven headings are gone: Plugin-shipped skills, Decision-helper skills, How workflows compose, How to switch modes, Acknowledgment protocol, Returning to /active, Autonomous Commit Format.
- One is still named elsewhere. `docs/audiences/owner.md:17-18` lists "the global CLAUDE.md's "Running questions document" and "Returning to /active"" under "Evidence read". That is a record of what was read, so the map's word "live" arguably covers it. Row 98 has no such qualifier.
- The content survives at `global-instructions/CLAUDE.md:111`, so no reader loses a rule.
- Precise version for the commit message: "The headings that live pointers name are kept".

**Evidence:** `docs/audiences/owner.md:17-18`, `global-instructions/CLAUDE.md:111`

---

## Claim 5: Roadmap statements

**Location:** `docs/roadmap.md:42-55`, `docs/roadmap.md:145`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the sizes, the rubric path, the two Ideas to close, "14 of 401" and what the scripts and hook lack today; does not establish that the 14 entries really needed a table.
**Legibility-target:** for-orchestrator-synthesis

- "14 of 401" reproduces when the pattern is a `**[1]` option row. Other simple patterns give 13 or 23, which "by a simple pattern" allows for.
- `questions.sh next-id` prints only the ID. `hooks/log-usage.sh` has no mention of `guides` (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `docs/roadmap.md:145`, E2, E4

---

## Claim 6: Map, size line and "full text of 'Gloss every reference'"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:5`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the byte counts and byte-identity of that bullet; the headings clause is Claim 4.
**Legibility-target:** for-orchestrator-synthesis

The sizes are 39,237 and 13,176 bytes, and `cmp` on the bullet reports no difference.

**Evidence:** `global-instructions/CLAUDE.md:119`, E2

---

## Claim 7: Map, choice 1 (pushing in /away)

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:11-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two quotes, the interim's wording and the subagent note; does not establish that nothing ever reaches this repo's remote (a pushed `origin/proposal/…` branch exists), nor whether later pushes to an already open draft PR need asking.
**Legibility-target:** for-orchestrator-synthesis

- Old /away list: "Opening draft PRs" (old line 220), with no mention of pushing. Old sample: "I will commit and push autonomously after each completed step." (old line 190).
- New: "open draft PRs (pushing the feature branch you made for one is part of that; ask before any other push)" (`global-instructions/CLAUDE.md:103`). Option [1] says the same.
- One piece of evidence the map doesn't mention: the old /active list named "Pushing to remote" as needing approval (old line 200), while the /away list added only commits and draft PRs. That slightly favours the interim's reading.

**Evidence:** `global-instructions/CLAUDE.md:93`, `global-instructions/CLAUDE.md:103`, old file lines 186-221

---

## Claim 8: Map, choice 2 (build loops and `guides/owner-questions.md`)

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:17`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the floor refuses the global file, that no floor rule names the guide, and that the proposed settings line parses; does not run a full `--merge` of such a branch.
**Legibility-target:** for-orchestrator-synthesis

- The floor refuses instruction files: `elif isstart "$1"; then TRUTH_WHY="instr"` (`scripts/lib/dev-cycle-read.sh:1012`). None of the rules through `:1018` matches `guides/`.
- `docs/dev-cycle.md:48-51` says that everything else a brief lists can self-merge, and names `guides/`.
- With the proposed line in a temp repo, `--settings` prints "never workflows/ guides/owner-questions.md set" and keeps "policy self-merge set".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `scripts/lib/dev-cycle-read.sh:1087-1106`, `docs/dev-cycle.md:44-51`, E3

---

## Claim 9: Map, "Read these closely", points 1-9

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:23-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every quote, row number and described change in the nine points; does not establish the risk predictions or how often a workflow will be missed.
**Legibility-target:** for-orchestrator-synthesis

- Point 1: the old rows with keyword lists are exactly 3, 4, 5, 9, 10 and 12, and new row 12 keeps two examples.
- Point 2: the quote matches `global-instructions/CLAUDE.md:7`. The default-row change is at `:11`.
- Point 3: all seven skills are in `guides/skill-trigger-guide.md`.
- Point 4: `questions.sh check` passed (exit 0) on a `you: judgment` entry with no options table.
- Points 5-9: these match new lines 138, 87, 75, 23 and 57, and 67. The items needing approval are the same as in old lines 223-225.

**Evidence:** `global-instructions/CLAUDE.md:7-26`, `global-instructions/CLAUDE.md:57`, `global-instructions/CLAUDE.md:67-87`, `global-instructions/CLAUDE.md:138`, E2

---

## Claim 10: Map, "Smaller changes of meaning"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:35-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the truth of all six bullets; does not establish that the list is complete (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

All six match the old and new text. The hook is still wired (`hooks/wiring.json:60`), and `guides/sandbox-tool-map.md` says "`sed` removed from allowlist" with a `deny-prefix: sed` marker. This session's settings have no `permissions.allow` array, so the live drift tests were skipped.

**Evidence:** `hooks/wiring.json:60`, `guides/sandbox-tool-map.md:35`, `guides/sandbox-tool-map.md:77`, E1

---

## Claim 11: Map, decision tree row: "Examples, keywords and notes dropped, except: row 1 … row 3 … row 6 … and row 8 …, which are in `guides/workflow-selection.md`"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:47`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of exceptions; "All 12 rows kept, in the same order" and the row 9 and row 12 statements are right.
**Legibility-target:** for-author

The four exceptions are right, but the sentence reads as if every other note is gone. The new table itself keeps several:

- row 3: "ahead of open-ended brainstorming" (`global-instructions/CLAUDE.md:17`)
- row 4: "for a bug, reproduce it first" (`:18`)
- row 8: the "can this work?" cue (`:22`)
- row 9: "its review-fix loop is required" (`:23`)

The error overstates the loss, so it hides nothing. Suggested addition: "The table still says that row 3 comes before brainstorming, that row 4 reproduces a bug first, and that row 9's review loop is required."

**Evidence:** `global-instructions/CLAUDE.md:15-26`, `guides/workflow-selection.md:109-116`

---

## Claim 12: Map, the other "Every section" rows

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:46-67`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all line ranges and each outcome except the decision-tree row (Claim 11) and the composition row's edit list (Claim 13); does not establish that every shortened sentence keeps its old force.
**Legibility-target:** for-orchestrator-synthesis

- All 22 line ranges match the old file.
- The dropped batch detail is in `workflows/parallel-worktrees.md`: one Agent call per item, merging in finish order, gating on the merged target.
- The scaffolding audit calls the 1-2 hours rule obsolete (`docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:12`).
- Router skills are explained in log row 66 and `guides/skill-creation.md:87-91`.
- Three notes did join the composition section: "most common composition", "Inside Divergent Design" and "RPI → its own verify step".

**Evidence:** `workflows/parallel-worktrees.md:20-75`, `guides/workflow-selection.md:105-119`, `guides/harness-feedback.md:24-33`, E2

---

## Claim 13: The map accounts for every old rule ("this lists the old file's rules and where each one went")

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:3`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers my own rule-by-rule pass over old lines 1-333; does not count dropped rationale or examples as rules.
**Legibility-target:** for-author

Every rule is kept or accounted for, apart from three small undisclosed changes:

1. **UI review's file types.** The old trigger named "TSX, JSX, CSS, SCSS, Tailwind classes, Unity C# UI components" (old line 95). The new one says "UI or any visual rendering code" (`global-instructions/CLAUDE.md:55`). The map says only "a shorter table". This is the one most worth a line, because it is a trigger cue like those point 1 lists. AGENTS.md and GEMINI.md keep the list.
2. **The workflow guide's default.** `guides/workflow-selection.md:9` and `:58` now limit the RPI default to non-trivial tasks. The map's "Other files changed" mentions only the row 9 and row 12 edits there. Point 2 discloses the same change for the global file.
3. **Composition notes.** "Each workflow's "When to pivot" section" became "Most workflows have" one (`guides/workflow-selection.md:119`), and the debugging handoff now points back to the global file. Both edits are right (4 of 10 workflow files have no such heading), but the map's list of small edits leaves them out.

**Evidence:** `global-instructions/CLAUDE.md:55`, `guides/workflow-selection.md:9`, `guides/workflow-selection.md:58`, `guides/workflow-selection.md:117-119`, E2

---

## Claim 14: Map, "Other files changed" and "If it goes badly"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:71-91`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that every changed file is listed and each description is true; the omission in the workflow-guide line is in Claim 13, and I did not run an install.
**Legibility-target:** for-orchestrator-synthesis

- All changed files outside `docs/reviews/` appear, apart from the map itself.
- The payload is baked into the image and staged by `install.sh`: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`).

**Evidence:** `devcontainer-config/install.sh:125-146`, `profiles/interview/README.md:10`, E4

---

## Claim 15: New global file: every path, skill, workflow and script it names exists

**Location:** `global-instructions/CLAUDE.md:3-144`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers existence of all named guides, workflows, skills, scripts and plugin directories, and that each guide holds what is claimed; the exception is Claim 16. Project paths such as `docs/thoughts/` are conventions and were not resolved.
**Legibility-target:** for-orchestrator-synthesis

Nothing was missing. The router tests pass, so each workflow in the table that has a router can be invoked as a skill.

**Evidence:** `global-instructions/CLAUDE.md:15-26`, E1, E2

---

## Claim 16: "Other skills trigger from their own descriptions; `guides/skill-trigger-guide.md` compares them and lists useful plugins"

**Location:** `global-instructions/CLAUDE.md:51`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which skills the guide mentions; the plugin half is right, and all seven former decision helpers are covered.
**Legibility-target:** for-author

Twelve of the 37 skills are not in the guide. Eight are workflow routers. The other four are `audience-profiles`, `constraints-builder`, `dev-cycle` and `reader-testing`. The guide's own line 5 ("a superset covering all skills") has the same gap from before this branch. Precise version: "compares most of them".

**Evidence:** `guides/skill-trigger-guide.md:5`, E2

---

## Claim 17: New global file read cold: no sentence contradicts another

**Location:** `global-instructions/CLAUDE.md:1-144`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers contradictions between sentences; does not establish how a model will weigh them.
**Legibility-target:** for-orchestrator-synthesis

The pass 2 conflict is resolved: "Answer a question directly unless a row matches it" (`:7`) now agrees with rows 3, 4 and 8 and with the default (`:11`). Two soft spots remain, neither a contradiction:

- Row 4, "The goal is to explain" (`:18`), can match an ordinary "explain this function" question. The old row had the same breadth, and map point 2 says such questions still go to their rows.
- "pushing the feature branch you made for one is part of that; ask before any other push" (`:103`) doesn't say whether later pushes to the same open draft PR are included.

**Evidence:** `global-instructions/CLAUDE.md:7-26`, `global-instructions/CLAUDE.md:85-105`

---

## Claim 18: `guides/owner-questions.md` text is "unchanged except that a phrase about where the text sits is gone, another is reworded, and the code fence has a language tag"

**Location:** `guides/owner-questions.md:3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers old lines 237-289 against the guide's lines 7-57.
**Legibility-target:** for-orchestrator-synthesis

The diff shows exactly those three edits, plus the "Gloss every reference" bullet, which the same paragraph says stays behind.

**Evidence:** `guides/owner-questions.md:3-57`, E2

---

## Claim 19: The other changed guides and `profiles/interview/README.md`

**Location:** `guides/README.md:35-37`, `guides/cross-project-setup.md:7-9`, `guides/skill-creation.md:43-49`, `guides/skill-trigger-guide.md:119-128`, `guides/workflow-selection.md:44-58`, `profiles/interview/README.md:10`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed lines; does not cover plugin install behavior inside the sandbox, which was carried over and not run.
**Legibility-target:** for-orchestrator-synthesis

The descriptions match the new layout. "a test limits the file's size" is true, and adding the same trigger to AGENTS.md and GEMINI.md matches what check 13 warns about. The paste check (13 of 13) and the guide index test pass.

**Evidence:** `guides/skill-creation.md:43`, `guides/cross-project-setup.md:7`, E1, E4

---

## Claim 20: `scripts/health-check.sh` check 13: reports skills the global file names and a sibling doesn't, not the reverse, which "would warn on every run"

**Location:** `scripts/health-check.sh:1227-1230`, map line 80
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function on this tree and on a fixture built like the new test's; I did not run `test/scripts/health-check.bats` itself, as the brief forbids it.
**Legibility-target:** for-orchestrator-synthesis

- On the fixture, the new check warns for `only-global` against both siblings and never mentions `only-sibling`. Main's version warns about both, so the new test's last assertion would fail on the old code.
- On this tree, main's version prints two warnings naming 13 skills each. The new one prints "No semantic divergence detected".

**Evidence:** `scripts/health-check.sh:1227-1240`, `test/scripts/health-check.bats:864-876`, E2, E4

---

## Claim 21: Size-test comment: "they grew by about 9 KB in two months"

**Location:** `test/agents-gemini-sync.bats:123-125`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 2026-09-11 to 2026-11-06; growth stopped after that, so it does not describe the latest two months.
**Legibility-target:** for-orchestrator-synthesis

The file was 30,343 bytes at c56be810 (2026-09-11) and 39,240 at 407a2714 (2026-11-06), about 8.9 KB more in eight weeks. The function comment ("Prints nothing and succeeds when FILE is at most MAX bytes") matches the code and passes its tests.

**Evidence:** `test/agents-gemini-sync.bats:120-145`, E1

---

## Claim 22: Commit 80541c27: "Pushing in /away mode is narrowed to the feature branch made for a draft PR, which is all the old file implied"

**Location:** commit 80541c27 message body
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the clause "which is all the old file implied"; the narrowing itself is described correctly.
**Legibility-target:** for-author

The old file implied more. Its sample confirmation for a mode switch read "I will commit and push autonomously after each completed step." (old line 190). That is pushing after every step, not only for a draft PR. The map says so (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:11`), and so does the previous commit ("The old file only implied that /away pushes"). It matters because this is an open owner choice, and the commit body makes the interim look like the old rule. The map is right, so an owner reading only the map is not misled. Fix: reword the commit before merging, or state the correct account in the merge message.

**Evidence:** `global-instructions/CLAUDE.md:103`, old file lines 190 and 220

---

## Claim 23: The other commit-message statements

**Location:** commits 24b8a144, 4c6fcff7, 6fd504cc, 80541c27
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bodies except the clauses in Claims 4, 22 and 24.
**Legibility-target:** for-author

- "under 13 KB" (24b8a144) was true at that commit (12,600 bytes). HEAD is 13,176, and current documents say "about 13 KB".
- "needs a language tag on every fence" (4c6fcff7) is slightly broad: `guides/workflow-selection.md:11` has an untagged fence and the check passes, because `test/guides-paste-check.py` lists a few blocks it leaves out (`guides/README.md:5`).
- The remaining statements match the diffs. No action is needed beyond Claim 22.

**Evidence:** `guides/README.md:5`, `guides/workflow-selection.md:11`, E4

---

## Claim 24: Commit 6fd504cc: "The reading aid left out 12 changes of meaning. Four rules are restored"

**Location:** commit 6fd504cc message body
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers the two counts only; does not question that the fixes landed.
**Legibility-target:** for-orchestrator-synthesis

The counts come from pass 1's review records, which my task told me not to read. Checking them needs the rubric in `docs/reviews/` (paraphrased — no quote available because the source was out of bounds).

**Evidence:** commit 6fd504cc

---

## Claims Requiring Attention

### Incorrect
- **Claim 22** (commit 80541c27 body): says the draft-PR push is "all the old file implied", but the old sample confirmation said "commit and push autonomously after each completed step". Reword it, or correct it in the merge message.

### Stale
None.

### Mostly Accurate
- **Claim 13** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:3`): three small undisclosed changes. The UI review trigger lost its file-type list; the workflow guide's default now covers only non-trivial tasks; the composition notes had two more edits.
- **Claim 11** (same file, `:47`): says notes were dropped that the table still keeps (rows 3, 4, 8 and 9).
- **Claim 4** (`docs/decisions/log.md:121`): `docs/audiences/owner.md:17-18` still names the removed heading "Returning to /active", in a list of evidence read.
- **Claim 16** (`global-instructions/CLAUDE.md:51`): the trigger guide leaves out 12 skills, 4 of them not routers.
- **Claim 23** (commits 24b8a144, 4c6fcff7): true when written or slightly broad; no action needed.

### Unverifiable
- **Claim 24** (commit 6fd504cc): the counts need pass 1's review records.

## Goal-Alignment Note

- **Success criterion:** a verdict on every checkable claim in the map, row 98, the changed guides, comments and commit messages, plus a list of old rules whose change is not disclosed.
- **Answered:** yes, for all seven items in the brief. The undisclosed changes are the three in Claim 13. No approval, stop or destructive-operation rule is among them.
- **Out of scope:** whether the cuts are wise, the owner's two open choices, the whole-suite and `scripts/health-check.sh` results (the orchestrator's), and earlier review reports.
- **Escalate:** Claim 22, because it misdescribes the old rule behind an open owner choice. Claims 11 and 13 are one-line additions to the map, worth making because the owner reads it in place of the diff.
