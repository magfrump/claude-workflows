Commit: 4c6fcff7

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-slim-global (claude-workflows)
**Scope:** `git diff main...HEAD` (11 files), its two commit messages, and pointers elsewhere in the repo to the global instructions
**Checked:** 2026-12-25
**Commit:** 4c6fcff7
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 34 (split sub-claims counted separately)
**Summary:** 15 verified, 13 mostly accurate, 2 stale, 1 incorrect, 3 unverifiable

"Old" means `global-instructions/CLAUDE.md` at b73ac8a7, which is byte-identical to `main`'s copy and to the installed one (`fc/cmp.log`). "New" means the same path at HEAD. "Map" means `docs/working/rule-map-2026-12-25-slim-global-instructions.md`. `fc/` is `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/fc/`.

## Rules changed but not disclosed in the rule map (check 1)

I compared every old rule with the new file and its destination. Everything not listed here has a counterpart or is disclosed.

| # | Old rule | Now | Kind | Weight |
|---|---|---|---|---|
| U1 | Row 9 fires when "Work is ready to open a PR" (old:29) | "Work is ready to land or to open as a PR" (new:23). The map discloses the similar change to the code-review row, not this one. | Strengthened | High |
| U2 | "When running standalone skills, check if a full `code-review` pass would be more appropriate." (old:99) | Gone from the new file. The map says Skill routing is "**Kept**, as a shorter table". AGENTS.md:40 and GEMINI.md:40 still have it. | Lost | Medium |
| U3 | "**One task per session.**" and "start a new session for the actual coding" (old:140-144) | "Prefer one task per session, and a fresh session for implementation" (new:65) | Weakened | Medium |
| U4 | Acknowledgment example: "I will commit and push autonomously after each completed step." (old:186-192) | Gone. It was the old file's only explicit statement that /away pushes. The new file lists pushing only as an /active approval item (new:91). The map discloses only "the exact wording of the confirmation". | Lost statement; the rule is now only implied | Medium |
| U5 | Tooling gate "fires before `skill-creator` regardless of how the task was entered (decision tree, direct skill invocation, or ad-hoc…)" (old:75) | "Before building a reusable tool, search…" (new:47) | Weakened | Low-medium |
| U6 | Row 12: "User-started, no timer." (old:32) | Gone from the new file, and not in `skills/dev-cycle/SKILL.md`. AGENTS.md:36 still says "User-started". | Lost | Low |
| U7 | Plugins: surface them "when the local skills below don't fit and a plugin does"; "When both apply… use them together" (old:87) | Not in the new file or the guide. The guide keeps only the "Pairs with" note for frontend-design. | Lost | Low |
| U8 | UI review "After implementation, before PR"; security review "During implementation or review" (old:95-96) | UI: "after implementation". Security: no timing. | Weakened | Low |
| U9 | Hypothesis handoff: `tested:` is "the prediction the experiment ran", `learned:` is "the region of the search space the refutation eliminates" (old, item 5) | Field names kept, definitions gone | Weakened | Low |
| U10 | Tooling: "Lead with anything the user might not know exists" (old:64-75) | Gone | Lost | Low |
| U11 | Mention of the `UserPromptSubmit` batch reminder hook (old:62) | Gone, and not in `parallel-worktrees.md`, where the map says "the rest" is. The hook is still wired (`hooks/wiring.json:60`), so row 2 still gets a nudge. | Lost note, not a rule | Low |
| U12 | `sed -n` is not allowlisted (old Tool Preferences) | `sed` as a whole (new:138). This matches `guides/sandbox-tool-map.md`. | Broadened | Low |

---

## Claim 1: "cut from 39 KB to under 13 KB… question entries move to `guides/owner-questions.md`, workflow composition to `guides/workflow-selection.md`, and the plugin list to `guides/skill-trigger-guide.md`… (owner's roadmap idea, 2026-12-09)"

**Location:** `docs/decisions/log.md:121`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sizes, destinations and the roadmap source; does not establish that the moved text is unedited (Claims 12, 14, 26).
**Legibility-target:** for-orchestrator-synthesis

The file goes from 39,237 to 12,577 bytes (paraphrased — no quote available because these are byte counts). The roadmap says "**Trim the global instructions every agent loads** (owner, 2026-12-09, token brainstorm)" (`docs/roadmap.md:132`). All three destinations hold the sections.

**Evidence:** `docs/roadmap.md:132`, `guides/owner-questions.md:7-57`, `guides/workflow-selection.md:101-115`, `guides/skill-trigger-guide.md:119-128`

---

## Claim 2: "Section headings stay, because skills, scripts and guides point to them by name." (commit 24b8a144: "Headings are kept, so pointers from skills and scripts still resolve.")

**Location:** `docs/decisions/log.md:121`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers headings present or absent, and named pointers in skills, workflows, guides, patterns, hooks, scripts, test and the entry files; does not establish that the pointed-at content is still under the heading (it is not in Claims 29-30).
**Legibility-target:** for-author

Seven headings are gone: "Plugin-shipped skills", "Decision-helper skills", "How workflows compose", "How to switch modes", "Acknowledgment protocol", "Returning to /active" and "Autonomous Commit Format" (paraphrased — no quote available because this is a heading-set comparison). I found no pointer in the searched trees that names a dropped heading and still targets the global file. The precise version is "the headings other files point to stay". The map's line 5 already says that.

**Evidence:** `global-instructions/CLAUDE.md:5-134`, `guides/workflow-selection.md:101`

---

## Claim 3: "Q-456 [1] (measure before cutting instructions): the baseline run it asked for covered three design decisions and says nothing about these cuts"

**Location:** `docs/decisions/log.md:121`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the Q-456 entry and the baseline research doc say; does not establish that the exception was approved (Claim 32).
**Legibility-target:** for-author

Q-456 is answered `[1]`, "**[1] Measure first**" (`docs/working/questions-archive.md:14429`, `:14440`). The run used five fixtures: "three decisions with a planted hard constraint (dd1-dd3) and two negatives that must not route". It is also not wholly silent. The routing layer is "**Partly exercised (DD router only; decision tree and hooks not loaded in either arm)**". For the global file itself the row is right: "**Not exercised.** `--safe-mode` loads no CLAUDE.md in either arm", and "No cut is proposed for the over-trigger… routing-layer or global-hygiene clusters". Precise version: "covered three design decisions and two non-decisions, and never loaded the global file".

**Evidence:** `docs/working/questions-archive.md:14427-14446`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md` (sections "What exists", "Routing layer", "Global CLAUDE.md hygiene", "For the dev cycle")

---

## Claim 4a: "39,237 bytes before, about 12.6 KB after."

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:5`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte sizes at b73ac8a7 and HEAD; does not establish token counts.
**Legibility-target:** for-orchestrator-synthesis

39,237 and 12,577 bytes (paraphrased — no quote available because these are byte counts).

**Evidence:** `global-instructions/CLAUDE.md:1-142`

## Claim 4b: "The first draft was 9.8 KB."

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:5`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers committed history only; does not establish whether an uncommitted draft existed.
**Legibility-target:** for-orchestrator-synthesis

The first committed version is 12,600 bytes (paraphrased — no quote available because this is a byte count of the blob at 24b8a144). No 9.8 KB version is in branch history.

**Evidence:** commit 24b8a144

---

## Claim 5: "These are the changes most likely to alter how sessions behave. The rest is shortening or moving."

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:9`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the second sentence ("The rest is shortening or moving"), which carries the verdict; does not judge which changes matter most.
**Legibility-target:** for-author

Outside the seven points there are changes of meaning, not only length:

- Row 9's trigger widened from "**Work is ready to open a PR**" (old:29) to "Work is ready to land or to open as a PR" (new:23).
- "**One task per session.**" became "Prefer one task per session" (new:65).
- The full-review check for standalone skills (old:99) is gone.
- The statement that /away pushes autonomously is gone.

The owner reads the map instead of the diff, so this sentence tells them not to look for these. Fix: add U1-U5 to the numbered list or the table, and soften the sentence.

**Evidence:** `global-instructions/CLAUDE.md:23`, `:49-57`, `:65`, `:81`, `:91`

---

## Claim 6: The seven "Read these closely" points, as facts about the diff

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:11-17`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each point's description of old and new text and what `questions.sh check` catches; does not establish the predicted risks or that the list is complete (Claim 5).
**Legibility-target:** for-orchestrator-synthesis

- **Point 1:** both row 2 quotes are in old:22. "or keywords:" appears in exactly rows 3, 4, 5, 9, 10 and 12. Row 12 keeps two examples.
- **Point 2:** the added sentence is at new:7.
- **Point 3:** the table has seven skills at old:107-113. `guides/skill-trigger-guide.md` covers all seven, at lines 47, 77, 91, 93, 95, 107 and 109.
- **Point 4:** an entry with no options table passes `check` (exit 0). One routed to `agent` fails: "✗ Q-002: route 'agent' is refused in questions.md".
- **Point 5:** "That does not cover a denial" (new:136).
- **Point 6:** the four named items and the catch-all match old:223-225 (new:85).
- **Point 7:** both quotes match (new:73).

(Points without quotes are paraphrased — no quote available because each compares several lines across two versions.)

Provenance: `bash fc/qprobe.sh`, cwd a fresh temp repo made by the script, 2026-12-25T09:49:36Z. The script exited 0; the inner `check` exits were 0 and 1.

**Evidence:** `global-instructions/CLAUDE.md:7,73,85,136`, `guides/skill-trigger-guide.md:47-109`, `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/fc/qprobe.log`

---

## Claim 7: Opening section: what was dropped, and "decision-log row 66 and `guides/skill-creation.md` have it"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the router explanation, its `review-fix-loop` exception and the first-match rule; does not establish that sessions read either file.
**Legibility-target:** for-orchestrator-synthesis

Row 66: "**Every workflow except `review-fix-loop` ships a router skill of the same name**". It also records that "the decision tree's first-match order decides when two routers could fire". The guide has "### Routers: how workflows reach the skill layer".

**Evidence:** `docs/decisions/log.md:89`, `guides/skill-creation.md:87-91`

---

## Claim 8: "All 12 rows kept, in the same order. Examples, keywords and notes dropped, except: row 1…, row 3…, row 6… and row 8…, which are in `guides/workflow-selection.md`"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:24`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row count, order, trigger wording and the four relocated notes; does not establish routing behaviour in live sessions.
**Legibility-target:** for-author

Count, order and all four relocated notes check out. For example: "skip to RPI step 7, Verify and loop" (`guides/workflow-selection.md:112`). Missing qualifiers: row 9's trigger is broader (U1), and row 12 lost "User-started, no timer" (U6).

**Evidence:** `global-instructions/CLAUDE.md:15-26`, `guides/workflow-selection.md:103-115`

---

## Claim 9: "All six kept. Example commands and the good/bad hypothesis pair dropped; `guides/debugging-examples.md` has worked examples"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six principles, log format, handoff path and verbatim-copy rule; does not cover the dropped `tested:`/`learned:` definitions (U9).
**Legibility-target:** for-orchestrator-synthesis

All six are at new:32-37. The guide has the same good/bad pair, "Something is wrong with date parsing" against a named `parseDate()` regex claim.

**Evidence:** `global-instructions/CLAUDE.md:32-37`, `guides/debugging-examples.md:5-20`

---

## Claim 10: Batch fan-out: "The rest is in `workflows/parallel-worktrees.md`. 'Merges as soon as it is clean' is gone, because the review loop has other exits"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:26`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each old step's destination and the exit-conditions reason; does not establish that the hook still routes well.
**Legibility-target:** for-author

Splitting, classifying, single-message dispatch, focused briefs, worktrees, the read-only exemption, finish-order merging and the merge gate are all in the workflow. It says an item "merges as soon as its loop has ended", and `workflows/review-fix-loop.md:61-69` lists three exits. The one thing not there is the reminder hook note (U11).

**Evidence:** `workflows/parallel-worktrees.md` (steps 1-4), `workflows/review-fix-loop.md:61-69`, `hooks/wiring.json:60`

---

## Claim 11: Tooling discovery "Kept, as one paragraph: the four places to look, the three choices, build only when chosen"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed elements and the skip condition; does not establish that direct `skill-creator` calls still hit the gate.
**Legibility-target:** for-author

Every listed element is at new:47. Not disclosed: the "regardless of how the task was entered" clause (U5) and "Lead with anything the user might not know exists" (U10).

**Evidence:** `global-instructions/CLAUDE.md:45-47`

---

## Claim 12: Plugin-shipped skills "Moved to `guides/skill-trigger-guide.md`"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:28`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the plugin list and install note; does not establish that plugins are installed.
**Legibility-target:** for-author

All plugins and the install facts moved. "If one of these isn't installed, install it rather than reimplementing it" is at `guides/skill-trigger-guide.md:128`. The text is reworded, and U7's two rules were dropped.

**Evidence:** `guides/skill-trigger-guide.md:119-128`

---

## Claim 13: Skill routing "Kept, as a shorter table. The code-review row now also names a branch about to merge"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:29`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three rows and the composition note; does not establish each skill's own trigger behaviour.
**Legibility-target:** for-author

Three rows are kept, and the broader code-review trigger is disclosed. Half of the composition note survives ("`code-review`, which covers the two above where they apply", new:57). The other half, checking whether a full review fits better, is lost (U2). Timing hints were trimmed (U8).

**Evidence:** `global-instructions/CLAUDE.md:49-57`, `AGENTS.md:40`

---

## Claim 14: How workflows compose "Moved to `guides/workflow-selection.md`"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:31`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a line diff of old:115-127 against the guide; does not judge the edits.
**Legibility-target:** for-author

It was moved and edited:

- "merges when clean" became "merges once its review loop has ended".
- The task-decomposition warning is gone from that bullet, but the same guide has its own comparison table for it.
- The debugging bullet now points back to the global file.
- Two bullets were added ("Inside Divergent Design" and "RPI → its own verify step"), plus the sentence "This is the most common composition".

(Paraphrased except where quoted — no quote available because the evidence is a multi-line diff.) Say "Moved, with small edits".

**Evidence:** `guides/workflow-selection.md:89-115`

---

## Claim 15: Context Packing kept with the same four items; Review Artifacts and Shared Thoughts shortened; Harness feedback kept, commands in its guide; Decision-helper table dropped

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:30,32,34-36`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rules in those sections; does not cover dropped lists of artifact types.
**Legibility-target:** for-orchestrator-synthesis

The four items are "what you know about the code involved, the invariants to preserve, the approaches to avoid, and any prior art" (new:61). `init`, `next-id` and `check` are in `guides/harness-feedback.md` under "How to file".

**Evidence:** `global-instructions/CLAUDE.md:59-77`, `guides/harness-feedback.md`

---

## Claim 16a: Session Hygiene "Shortened"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:33`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the section's rules; does not establish the effect of the softer wording.
**Legibility-target:** for-author

The entry lists two drops but not that the two remaining rules became preferences: "Prefer one task per session, and a fresh session for implementation" (new:65). See U3.

**Evidence:** `global-instructions/CLAUDE.md:65`

## Claim 16b: "which the scaffolding audit calls out of date, and the `/clear` advice, which only a user can act on"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the audit and roadmap say; does not establish that the audit is right.
**Legibility-target:** for-orchestrator-synthesis

Audit: "Compaction and 1M context made these obsolete". Roadmap: "Claude cannot run `/clear` itself".

**Evidence:** `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:12,47`, `docs/roadmap.md:134`

---

## Claim 17: Operating Modes: "Kept. Dropped: the note that Claude Code may intercept `/away` typed alone, and the exact wording of the confirmation"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:37`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers switching, default, uncertainty and acknowledgment rules; does not establish the owner's intended push policy in /away.
**Legibility-target:** for-author

All rules survive at new:81. But the dropped wording included "I will commit and push autonomously after each completed step", the only explicit statement that /away pushes (U4). The new /away list has "create commits, open draft PRs" and does not mention pushing (new:101).

**Evidence:** `global-instructions/CLAUDE.md:81,91,101`

---

## Claim 18: /active, /away: "Kept, every item"; Returning to /active and the commit format kept inside /away

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:38-39,41-42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every bullet at old:194-233 and old:291-306; does not cover the acknowledgment section's push example (Claim 17).
**Legibility-target:** for-orchestrator-synthesis

Every item has a counterpart at new:83-109: the no-approval list, three /active approvals, approval in any mode, two stop conditions, defer-and-file, decision logging and the four-part summary (paraphrased — no quote available because this is an item-by-item match over about 50 lines). The `git branch -d` exception is intact.

**Evidence:** `global-instructions/CLAUDE.md:83-109`

---

## Claim 19: Running questions "Moved, except the 'Gloss every reference' rule, which stays unchanged, and a short statement of what goes where"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers text identity of the Gloss rule and presence of every other rule in the guide; does not establish that sessions open it.
**Legibility-target:** for-orchestrator-synthesis

The comparison prints "gloss identical: True". No other rule from old:237-289 is missing from the guide.

Provenance: `python3 fc/cmp.py > fc/cmp.log`, cwd the worktree, exit 0, 2026-12-25T09:56:21Z.

**Evidence:** `global-instructions/CLAUDE.md:117`, `guides/owner-questions.md:7-57`, `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/fc/cmp.log`

---

## Claim 20: General Principles "Kept, every item, shortened"; Tool Preferences "Kept with changes… Dropped: naming the Glob, Grep and WebFetch tools"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:43-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commit triggers (a)-(e), the other principles and each tool rule; does not cover dropped rationale, the `sed -n` to `sed` widening (U12) or whether sessions still prefer WebFetch to `curl`.
**Legibility-target:** for-orchestrator-synthesis

All five triggers, "when in doubt", the PR REST rule with its live check, and the denial, commit-file, stub and temp-file rules are at new:121-142 (paraphrased — no quote available because this is an item-by-item match). With WebFetch no longer named, the `curl`/`wget` preference survives only in `guides/sandbox-tool-map.md`.

**Evidence:** `global-instructions/CLAUDE.md:119-142`, `guides/sandbox-tool-map.md`

---

## Claim 21: Old line ranges in the "Every section" table, and "same order"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:23-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all 22 ranges, checked against heading and last-content lines at b73ac8a7; the old title and first sentence (1-5) have no row.
**Legibility-target:** for-orchestrator-synthesis

Every range starts and ends on its section (paraphrased — no quote available because the evidence is line-number output in `fc/cmp.log`). The 12 decision-tree rows are in the same order.

**Evidence:** `global-instructions/CLAUDE.md:15-26`

---

## Claim 22: "Other files changed" list

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:48-52`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the nine other files in the diff; does not establish that no further file needed changing (Claims 29-30).
**Legibility-target:** for-orchestrator-synthesis

The diff's 11 files are these nine, the global file and the map. Each workflow has a one-line pointer change (paraphrased — no quote available because this is a file list from `git diff --stat`).

**Evidence:** `workflows/codebase-onboarding.md:360`, `workflows/divergent-design.md:301`

---

## Claim 23: "It reaches sessions only at the next image install, so both the change and a revert need one."

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:56`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the documented install paths; does not establish which path the owner uses.
**Legibility-target:** for-author

It is right for the sandbox, where `~/.claude/CLAUDE.md` links to `/opt/claude-workflows/CLAUDE.md`. The host has its own target: `install.sh` copies the file into `~/.claude`, and "an edit to the checkout… does nothing until you rerun `install.sh`" (README.md). Precise version: "at the next install (image, or `install.sh`'s host target)".

**Evidence:** `README.md:8-30`, `devcontainer-config/link-claude-home.sh:16-17`

---

## Claim 24: Every path, guide, skill, script and heading the new global file names exists

**Location:** `global-instructions/CLAUDE.md:1-142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers named repo files, internal section names and that `code-review` covers UI and security review; does not cover per-project files such as another repo's `docs/roadmap.md`.
**Legibility-target:** for-orchestrator-synthesis

All named guides, workflows, skills and scripts exist, as do "Batch fan-out" and "Tooling discovery" (paraphrased — no quote available because these are existence checks). "One judgment per entry" is a bullet in the owner-questions guide.

**Evidence:** `guides/owner-questions.md:49`, `guides/skill-trigger-guide.md:43,97`

---

## Claim 25: "`find`, `fd`, `sed`, `wsl`, `hyperfine` and `terraform plan` are not on the permission allowlist"

**Location:** `global-instructions/CLAUDE.md:138`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the repo's guide; does not establish the owner's live allowlist.
**Legibility-target:** for-orchestrator-synthesis

It matches the guide's markers (`deny-prefix: find`, `fd`, `sed`, `wsl`, `hyperfine`, `terraform plan`). The live comparison in `test/sandbox-tool-map-drift.bats` skips here: "settings file has no permissions.allow array". Checking it needs a settings file with that list. The guide notes that `hyperfine --version` is allowed.

**Evidence:** `guides/sandbox-tool-map.md`

---

## Claim 26: "Everything below the line was moved from there on 2026-12-25, with only the two phrases that said where the text sits reworded."

**Location:** `guides/owner-questions.md:3`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a full line diff against old:237-289; does not judge the rules.
**Legibility-target:** for-author

The diff has four hunks:

1. The fence gained a `text` tag.
2. "which is also why the whole pattern is here rather than in a workflow doc" was deleted, not reworded.
3. The Gloss bullet was removed, which the preamble's previous sentence discloses.
4. "bar above" became "bar in the global instructions' "/away" section".

No rule changed. Precise version: "one phrase about location removed, one reworded, and a language tag added".

Provenance: `python3 fc/cmp.py > fc/cmp.log`, cwd the worktree, exit 0, 2026-12-25T09:56:21Z.

**Evidence:** `guides/owner-questions.md:11,30-31,57`, `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/fc/cmp.log`

---

## Claim 27: "Each workflow's 'When to pivot' section documents these handoffs in detail."

**Location:** `guides/workflow-selection.md:115`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the phrase occurs in each file in `workflows/`; does not check the pivot sections' content.
**Legibility-target:** for-author

Six of ten workflow files contain "When to pivot". `branch-strategy.md`, `pr-prep.md`, `review-fix-loop.md` and `task-decomposition.md` do not (paraphrased — no quote available because the claim covers absence of matches). The error is inherited from the old file. "Most workflows have…" would be right.

**Evidence:** `workflows/branch-strategy.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, `workflows/task-decomposition.md`

---

## Claim 28: Pointers and descriptions in the changed guides and workflows

**Location:** `guides/README.md:35-37`, `guides/cross-project-setup.md:7-9`, `guides/skill-creation.md:43-49`, `workflows/codebase-onboarding.md:360`, `workflows/divergent-design.md:301`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the changed lines; does not cover older text in those files.
**Legibility-target:** for-orchestrator-synthesis

Each target exists and holds what is described. The onboarding pointer names the "Codebase onboarding → RPI" note, which is in `guides/workflow-selection.md`. The skill-creation template's header, "| Diff touches | Skill |", matches new:53.

**Evidence:** `guides/workflow-selection.md:101-107`, `guides/owner-questions.md:9-28`, `global-instructions/CLAUDE.md:53`

---

## Claim 29: "(entry grammar: the global instructions' "Running questions document")" and "(global instructions: terminal entries collect into a single paste)"

**Location:** `skills/dev-cycle/SKILL.md:124`, `skills/dev-cycle/SKILL.md:608`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these two pointers in an unchanged file; the "One judgment per entry" (`:134`) and "Gloss every reference" pointers still find their names in the global file.
**Legibility-target:** for-author

The first pointer's heading still exists, but the grammar is now one hop away: "It has the entry grammar, the options table, the four `Needs:` routes" (new:115, about the guide). The second rule is no longer in the global file. It is in the guide: "Several terminal entries collect into a single paste" (`guides/owner-questions.md:39`). This skill files most question entries, so point both at `guides/owner-questions.md`, as `workflows/divergent-design.md:301` now does.

**Evidence:** `global-instructions/CLAUDE.md:113-115`, `guides/owner-questions.md:9-28,37-40`

---

## Claim 30: "using the same route names as the running-questions protocol in the global instructions"

**Location:** `skills/code-review/references/chat-synthesis.md:79-80`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the route names are defined; the reference lists its own names inline, so output is unaffected.
**Legibility-target:** for-author

The global file now mentions "the four `Needs:` routes" (new:115) without naming them. The names are in `guides/owner-questions.md:47`. Separately and before this branch, the reference's third name, `agent`, was already not one of the four owner routes.

**Evidence:** `global-instructions/CLAUDE.md:115`, `guides/owner-questions.md:47`

---

## Claim 31: "The guides paste check needs a language tag on every fence, and the health check wants the global file to name the same workflows as AGENTS.md and GEMINI.md, which leave out review-fix-loop.md."

**Location:** commit 4c6fcff7 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fence rule and the three files' workflow sets; does not establish that the full `scripts/health-check.sh` passes at HEAD, because my run never got its lock.
**Legibility-target:** for-orchestrator-synthesis

The paste-check suite passes, including "a fence the lists do not class fails: no tag, an unknown tag, never closed". All three files name the same nine workflows, without `review-fix-loop.md` (paraphrased — no quote available because this is a set comparison). The mismatch message is in the tests: "✗ In AGENTS.md but not global-instructions/CLAUDE.md: spike.md" (`test/scripts/health-check.bats:493`).

Provenance: `timeout 500 bats test/questions-doc.bats test/agents-gemini-sync.bats test/pivot-consistency.bats test/skills/workflow-routers.bats` plus the `test/*guides*.bats` and `test/*paste*.bats` files. Cwd the worktree, 2026-12-25T09:47:28Z to 09:49:00Z, exit 0, 100 ok. The paste-check file matched both globs, so it ran twice and the 100 includes duplicates.

**Evidence:** `test/scripts/health-check.bats:493,993-998`, `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/fc/bats.log`

---

## Claim 32: "exception to Q-456 [1] (measure first), approved in session" and "both found by the test suite, not by a reader"

**Location:** commits 24b8a144 and 4c6fcff7 (message bodies)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the repo records; does not dispute either statement.
**Legibility-target:** for-orchestrator-synthesis

Both describe session events. The branch holds no owner answer for the exception; row 98 records the exception but cites no approval (paraphrased — no quote available because the claim covers absence of a record). The shared brief says it was owner-approved. The owner can settle it.

**Evidence:** `docs/decisions/log.md:121`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:9`): "The rest is shortening or moving" is false. Row 9's trigger widened, session rules softened, and the full-review check and the /away push statement are gone. Disclose U1-U5.

### Stale
- **Claim 29** (`skills/dev-cycle/SKILL.md:124`, `:608`): the entry grammar and terminal-paste rule moved; point to `guides/owner-questions.md`.
- **Claim 30** (`skills/code-review/references/chat-synthesis.md:79`): route names are now defined in `guides/owner-questions.md`.

### Mostly Accurate
- **Claim 2** (`docs/decisions/log.md:121`): seven headings were dropped; say "the headings other files point to stay".
- **Claim 3** (`docs/decisions/log.md:121`): the run also had two non-decision fixtures and partly exercised DD routing; it never loaded the global file.
- **Claim 8** (map:24): disclose row 9's wider trigger and row 12's lost "User-started".
- **Claim 10** (map:26): the reminder-hook note is not in the workflow.
- **Claim 11** (map:27): disclose the lost "regardless of how the task was entered".
- **Claim 12** (map:28): two plugin rules were dropped in the move.
- **Claim 13** (map:29): disclose the lost full-review check.
- **Claim 14** (map:31): say "moved, with small edits".
- **Claim 16a** (map:33): disclose that rules became preferences.
- **Claim 17** (map:37): disclose the lost push statement, or state the /away push rule in the new file.
- **Claim 23** (map:56): the host install is separate from the image.
- **Claim 26** (`guides/owner-questions.md:3`): one phrase was deleted, one reworded, and a fence tag added.
- **Claim 27** (`guides/workflow-selection.md:115`): four of ten workflows have no "When to pivot" section.

### Unverifiable
- **Claim 4b** (map:5): needs the uncommitted first draft.
- **Claim 25** (`global-instructions/CLAUDE.md:138`): needs a settings file with a `permissions.allow` list.
- **Claim 32** (commit messages): needs the owner or the session transcript.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check skill's format that verdicts every checkable claim in the rule map, the decision-log row, the changed guides and the commit messages."
- **Answered:** all six numbered checks. No approval or stop rule was lost. The main problem is the rule map's completeness: 12 undisclosed changes, five worth telling the owner about (U1-U5).
- **Out of scope:** whether the cuts are wise, and older inaccuracies in unchanged text.
- **Escalate:**
  - Whether /away should push without asking. The old file said so only in an example sentence and the new one is silent, so the owner should confirm the intent.
  - The full health check is not confirmed at HEAD. `scripts/health-check.sh` waited on another session's lock and hit my 580 s timeout (exit 124). A filtered `test/scripts/health-check.bats` run also timed out with no results. Run it before merging.
- **Decisions I made:**
  - Grouped similar Verified claims.
  - Rated Claim 5 Incorrect rather than Mostly accurate, because the owner relies on that sentence to skip the diff.
  - Did not append to `docs/reviews/hallucination-patterns.md`: the brief forbids edits, and Claim 5 is an omission, not a fabricated symbol.
  - The Bash guard refused several of my commands that named instruction files next to a redirect. I used redirect-free commands and a read-only comparison script, the route its message offers for reads. No repo file was changed.
