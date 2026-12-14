# claude-workflows audit: scaffolding for weaker models

Dec 14, 2026 · @Mitchell Owen

## Summary

The harness's real problem with current models is over-triggering and accretion, not under-performance: the nudges written to make Claude 3.x/4.0 use a workflow now push Opus 5.5 into heavier process than the task needs, and about 1 MB of instruction text keeps growing. Shouting is already mostly gone (one MUST in the global file, zero in workflows), so de-capsing is not the work.

Highest-value changes, in order:

1. **Remove under-trigger nudges (80%).** The batch fan-out hook plus decision-tree row 2 ("the bar is low", "Do NOT collapse a batch"), the divergent-design hook matching a bare "vs", row 3's keyword list ("architecture", "pros and cons"), "when in doubt, run it" in self-eval, "even for 2+2" in arithmetic-eval, and matrix-analysis's "Do not evaluate items yourself". Anthropic's current guidance says exactly this: prompts written against undertriggering now overtrigger, "If in doubt, use \[tool\]" causes it, and Opus 5 delegates to subagents more readily than earlier models.
2. **Retire the 200k-window context machinery (75%).** The global "effectiveness degrades after \~1-2 hours" rule, RPI's checkpoint file and context-cost fields, task-decomposition's context trigger, and code-review's 25k shared-block budget sized to "12% of a 200k window". Compaction and 1M context made these obsolete. Keep cross-day handoff docs, which serve you rather than the model.
3. **Stop reading the override log whole on every review (85%).** `docs/reviews/override-log.md` is 469 KB (about 117k tokens), read in full on each code-review run, loop passes included. A script pre-filter by path and category, with the model judging only candidates, keeps the protection at a fraction of the cost. This is accretion, not model weakness, but it is the single largest recurring token cost found.
4. **Re-pin or drop the Haiku 4.5 fix-drift check (75%).** `scripts/lite-review.py` defaults to `claude-haiku-4-5-20251001` inside the live review-fix loop, while code-review's own table says "Never run a critic on haiku" and log row 92 records it reporting 0 of 25 findable rows. Separately, mark every model-tier table "measured on \<models, date>" and attach it to dev-cycle's existing model-change audit.
5. **Strip ritual anti-drift output (70%).** Verbatim success-criterion echoes with re-dispatch on paraphrase, per-persona goal preambles, Task-status updates on every read, and "prove you ran it" tokens (`← carried from`, `Decisions referenced:`). Keep Out of scope / Escalate / Decisions I made: silent assumptions are still a live failure.
6. **Cut format policing that serves grep tests or older models (70-80%).** The forced words "boring" and "money" in critic output, divergent-design's 14-slot display template key, onboarding's five skip-note formats and its forced quota of unknowns (which now invites invented filler).
7. **One owner per rule (70%).** 290 Done-when checklist items (45 KB, about 10% of the workflows) mostly restate their bodies; "Important Reminders" sections restate skills; the 400/800 cap, freshness check and 500-line limit each appear 4-6 times. Current models follow links.
8. **Delete dead residue of the retired self-improvement loop (90%).** Round-claim sections and "separability notes" that no script reads (log row 93 retired the loop on 2026-12-06).

Pushback on the framing: much of what looks like scaffolding is measured and still earns its place on current models. The k=3 fact-check replication shows 75-90% verdict agreement in recent reports, still below the skill's own 90% falsifier; the review-fix loop's cap and narrow-fix discipline target over-patching that the December data still shows (76 of 97 red/amber rows came from the loop's own fixes). Keep those. The gap to close is measurement: no eval runs a no-workflow Opus 5.5 baseline, so most "loosen" verdicts below are judgments, not results. Adding that arm to the existing divergent-design and RPI fixtures is the cheapest way to turn hunches into numbers before cutting.

## Method and evidence

I read a shallow clone of magfrump/claude-workflows at commit 97d22f9 (2026-12-10), read only: no changes, PRs or issues. I read the always-loaded `global-instructions/CLAUDE.md` and the hooks myself, and had three parallel readers go through all workflows and patterns, every skill, and the non-security guides. I spot-checked the load-bearing claims against the files: sizes, the Haiku pin, the "2+2" and "vs" rules, the forced keywords and checklist counts.

Evidence for "does the current model still show this failure":

- **Anthropic's current prompting guide** ([source](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)), which covers Opus 5.5 and Fable 5.2. It says: newer models are more responsive to the system prompt, so prompts built against undertriggering now overtrigger; soften "CRITICAL: You MUST"; "If in doubt, use \[tool\]" causes overtriggering; Opus 4.6 and Opus 5 over-delegate to subagents; latest models are "extremely effective at discovering state from the local filesystem"; compaction lets work continue without stopping early. It also says Opus 5's default replies "can run long", so not every length rule is obsolete.
- **The repo's own records**: decision log rows, the override log, review artifacts in `docs/reviews/`, and failure-patterns. These are cited per item.
- **My own reasoning**, marked HUNCH where nothing measured backs it.

Size context: workflows and patterns are 447 KB, skill bodies about 690 KB, guides about 400 KB. The global CLAUDE.md (39 KB, about 10k tokens) loads every session. A typical feature path (RPI, pr-prep, review-fix loop, requesting-user-input) loads about 170 KB (about 43k tokens) of instructions before any review skill runs.

Confidence is my probability that the verdict is right for your setup. Items are grouped by area, roughly most valuable first within each group.

## Item list

Line numbers are from commit 97d22f9. "Conf." is my confidence that the verdict is right.

### Global instructions and hooks

| # | Path | Guards against | Proposed change | Verdict | Conf. | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| G1 | `hooks/batch-feedback-routing-reminder.sh:26-71`; `global-instructions/CLAUDE.md:22` (row 2) | Older models collapsing a batch of asks into one sequential pass | Fire on human prompts only, not tool notifications; drop "the bar is low" and "Do NOT collapse" | Loosen | 75% | Anthropic guide: Opus 5 delegates more readily; HUNCH on orchestrator noise |
| G2 | `hooks/dd-routing-reminder.sh:47` | Divergent design (DD) being skipped for multi-option decisions | Drop, or match only "which approach" / "should we use X or Y"; the bare `vs` regex fires on "tabs vs spaces" | Drop | 70% | Anthropic guide; competing brainstorming skill removed (decision 013) |
| G3 | `global-instructions/CLAUDE.md:23` (row 3) | DD losing to a brainstorming skill at selection time | Replace the keyword list ("architecture", "pros and cons", "X vs Y") with the "3+ viable options on a tradeoff axis" test | Loosen | 75% | Decision 013; overtriggering guidance |
| G4 | `global-instructions/CLAUDE.md:142-144` | 200k-window exhaustion: "effectiveness degrades after \~1-2 hours" | Drop the time claim and the checkpoint advice; keep a fresh session as an option for cross-day work | Loosen | 75% | Anthropic guide: compaction, state recovery from the filesystem |
| G5 | `global-instructions/CLAUDE.md:131-138` | Shallow reading and hallucinated APIs | Keep, in plain words, here only; it is restated about 7 times elsewhere (S18) | Keep | 60% | Anthropic guide ships its own investigate-before-answering prompt |
| G6 | `global-instructions/CLAUDE.md:252-260` | Models deferring commits indefinitely | Drop "When in doubt, commit"; keep triggers (b) loop state and (e) before risky operations | Loosen | 55% | HUNCH |
| G7 | `global-instructions/CLAUDE.md:188-192` | Silently missed mode switches | Keep the acknowledgment; drop the file's one MUST | Keep | 60% | Cheap, and it serves you |
| G8 | `global-instructions/CLAUDE.md:64-75` | Reinventing tools that already shipped | Drop the local `ls` steps (the native skill list covers them); keep the marketplace check and your use/extend/build choice | Loosen | 55% | Overlaps the native skill listing |
| G9 | `global-instructions/CLAUDE.md:40-44` | Thrashing on bugs without a reproduction | Keep the loop and the 3-hypothesis escape hatch; loosen the required `Hn:` line grammar and the verbatim copy into the RPI doc | Keep | 60% | Good process; the format rules are HUNCH |
| G10 | `global-instructions/CLAUDE.md:237-300` | You re-deriving options the agent already weighed | Keep: the questions grammar is an interface for you, not model scaffolding | Keep | 85% | Q-020 |
| G11 | `global-instructions/CLAUDE.md:13` | Paraphrasing a changing workflow from memory | Keep | Keep | 70% | Docs change faster than any model's recall |
| G12 | `global-instructions/CLAUDE.md` (gh pr edit note) | `gh pr edit` failing silently | Keep: a tool fact, not a model weakness | Keep | 85% | Environment behavior |

### Workflows and patterns

| # | Path | Guards against | Proposed change | Verdict | Conf. | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| W1 | `workflows/research-plan-implement.md:203-204, 293-343, 450-452` | Context exhaustion: checkpoint file, estimated/actual context cost, 2x overrun protocol | Drop all three; keep a slim handoff doc for real cross-day stops, with its verify-command status block | Drop | 80% | Line 339 says the checkpoint "contains no new information"; 4 of 14 plans have one; a model cannot measure its own token use |
| W2 | RPI `:65-72, 156-166, 392-398`; DD `:428-434`; spike `:163-165`; onboarding `:384-386` | Goal drift on long tasks (Task-status header, update on every read) | Define the header once; keep Goal and "considered and discarded"; drop the cite locator, update-on-read and RPI step 5 | Loosen | 70% | Breaks the repo's own one-source-of-truth rule (constraints S3); write churn |
| W3 | `workflows/divergent-design.md:241-348, 413-424` | Unreadable decision dumps; ignored formats | Keep one compact example and the A/B/C path split (path C prevents hangs in non-interactive runs); drop the 14-slot token key, structure gate and triple card spec | Loosen | 70% | About 21 KB per DD run; Opus 5.5 eval outputs already reproduce the banner |
| W4 | `workflows/pr-prep.md:187-193, 398`; DD `:65, 111`; task-decomposition `:78` | Silently skipped steps ("carried from", "Decisions referenced", "explicitly skipped" tokens) | Drop; no script reads them | Drop | 65% | pr-prep:398 calls it a round-1 rejection retry from the retired loop |
| W5 | `workflows/research-plan-implement.md:121-141` | Skipped failure-pattern check | Keep the `Failure-pattern grep:` line (build-loop.sh:1845 parses it); cut its 3.2 KB grep-flag tutorial to 3 lines | Loosen | 85% | Machine-checked |
| W6 | DD `:344-346, 445, 459`; `pr-prep.md:109-129` | Nothing still running: round-claim sections and separability notes | Delete | Drop | 90% | Log row 93 retired the self-improvement loop on 2026-12-06 |
| W7 | `workflows/divergent-design.md:77` | Re-deriving past decisions | Replace the full scan of `docs/decisions/log.md` (157 KB, about 39k tokens) with one targeted grep | Loosen | 80% | Overlaps the step 1.0 grep |
| W8 | `workflows/task-decomposition.md:12, 44-197` | Context degradation; contradictory sub-agent output | Drop the context trigger; keep the wall-clock rationale; fold contracts, reconcile and coverage table into one paragraph | Loosen | 70% | Anthropic guide on subagent overuse |
| W9 | `patterns/orchestrated-review.md:87, 97`; `codebase-onboarding.md:97` | Sub-agents retargeting or ignoring the schema | Drop "restated verbatim" and both re-dispatch-on-paraphrase rules; keep Answered / Out of scope / Escalate | Drop | 75% | HUNCH: a harmless paraphrase now costs a full re-dispatch |
| W10 | `workflows/codebase-onboarding.md:112-164, 248-279, 303-356, 442-444` | Placeholders and missing sections | One sentence for absent sections; script steps 10-11 or drop them | Loosen | 75% | A 2.1 KB spec for one status line |
| W11 | `workflows/codebase-onboarding.md:299` | Claiming to understand everything | Drop the "at least one unknown per category" quota; keep "list real unknowns" | Drop | 80% | A quota now invites invented filler |
| W12 | All workflows (290 Done-when items, 45 KB) | Incomplete step execution | Keep Done-when only for checkable outputs: files, commits, gates | Loosen | 70% | Most items restate their own body |
| W13 | `workflows/research-plan-implement.md:175-201` | Missed parallelism in away-mode plans | Make the Implementation-order block optional, one line, no example | Loosen | 70% | HUNCH |
| W14 | `workflows/research-plan-implement.md:228-263` | Shallow plans; boilerplate `git revert` rollbacks | Keep both requirements; cut the worked examples to 2 sentences | Keep | 65% | Log row 80 |
| W15 | RPI `:237, 354`; `workflows/spike.md:201` | Skipped design review and pre-mortem | Raise architecture-review to new cross-module interfaces (it fires on 144 of 190 plans); pre-mortem only on high-stakes spikes; keep test-strategy auto-invoke | Loosen | 65% | Line 281: manual test-strategy was "reliably skipped" |
| W16 | `workflows/pr-prep.md:51-72, 131-148, 366-394, 499-509`; `review-fix-loop.md:32-47` | Inconsistent mechanical steps ("Do not skip this step" twice) | Move the bash into tested scripts | Loosen | 75% | Constraints S4 |
| W17 | 400/800 cap (6 places), freshness check (4), 500-line limit (5) | Early models not following cross-references | One owner per rule, links elsewhere | Loosen | 75% | review-fix-loop.md:8 already claims single ownership |
| W18 | `workflows/divergent-design.md:205-220` | Single-agent calibration drift in matrices | Replace the 5.6 KB opt-in block with a pointer to matrix-analysis | Drop | 75% | HUNCH: cross-cell anchoring is modest now |
| W19 | `workflows/parallel-worktrees.md:16, 56-58` | Sequential collapse of a batch | Fan out when items are non-trivial, not "when in doubt"; keep per-item review and worktree isolation | Loosen | 60% | Anthropic guide; Q-076 for per-item review |
| W20 | `workflows/review-fix-loop.md:24-47, 116-123, 162-206` | Over-patching and runaway loops | Keep the 3-iteration cap, narrow-fix rule and divergence detection | Keep | 85% | Dec 2026: 76 of 97 red/amber rows came from the loop's own fixes |
| W21 | `workflows/review-fix-loop.md:51-59` | Loop-count drift | Keep the iteration header; drop "Skipping the header is itself an error" | Loosen | 55% | Counter is reconciled from artifacts anyway |
| W22 | `patterns/requesting-user-input.md` | Bare "Approve?" prompts | Keep the four-property checklist; trim the preview section at 80-93, which duplicates DD | Keep | 85% | Good HCI, not scaffolding |
| W23 | `workflows/spike.md:102` | Slow early agents (timebox as "5-15 tool calls") | Anchor the timebox on the question, not a tool-call count | Loosen | 55% | Low value |

### Review, verification and dev-cycle skills

| # | Path | Guards against | Proposed change | Verdict | Conf. | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| C1 | `skills/code-review/SKILL.md:73-76, 171-179` | Re-arguing settled overrides | Script-filter `docs/reviews/override-log.md` (469 KB, about 117k tokens, read whole each run) by path and category; model judges candidates; archive old rows | Loosen | 85% | Measured file size; decision log row 25 |
| C2 | `scripts/lite-review.py:70` | Stale prose after fixes (cheap drift check) | Re-pin off `claude-haiku-4-5-20251001` and re-run the row-92 replay, or drop | Drop | 75% | Log row 92: 0 of 25 findable rows reported; code-review:982 says never run a critic on haiku |
| C3 | `skills/code-review/SKILL.md:423-436, 965-999` | Weak-model false "clean" verdicts | Keep explicit pins; label tables "measured on \<models, date>" and re-measure from dev-cycle step 4b on model change | Loosen | 70% | Data from July-Aug 2026; `opus`/`sonnet` aliases now resolve to newer models |
| C4 | `skills/code-review/SKILL.md:417-669` | Unstable single-sample Incorrect verdicts | Keep k=3 with most-severe-wins; add a script that tallies agreement so the falsifier gets checked | Keep | 75% | Recent reports: 75-90% agreement, below the skill's 90% bar |
| C5 | `skills/code-review/SKILL.md:1017-1075` | Critics self-certifying "safe" | Keep endorsement verification | Keep | 75% | Independent checks reduce correlated error at any capability |
| C6 | code-review `:881, 1013, 1078`; draft-review `:202, 226, 279, 285` | Premature synthesis; lost subagents ("NOW, and ONLY now", "count the results") | Drop the emphasis and duplicates; sequencing is already stated in Execution rules | Drop | 80% | Anthropic guide: soften aggressive language |
| C7 | code-review `:1295-1361`; draft-review `:565+`; self-eval `:308+`; code-fact-check `:526+`; fact-check `:602+` | Rules lost deep in long skills ("Important Reminders") | Drop, or one-line anchors | Drop | 70% | Restatements drift from the canonical text |
| C8 | `skills/code-review/SKILL.md:139-152, 331-352` | Reviewer context exhaustion (25k budget, "12% of a 200k window", 1000-line split) | Re-derive against current windows; keep the split only for standalone large PRs | Loosen | 60% | Decision 032; recall vs self-read still unmeasured (Q-308) |
| C9 | code-review `:518-532, 944-958`; draft-review `:182-196, 257-270` | Subagent goal drift (verbatim success-criterion echo) | Drop the verbatim echo; keep Out of scope and Escalate, which feed the dead-letter rule | Loosen | 55% | Dead-letter rule rests on a measured e8 miss |
| C10 | `skills/code-review/SKILL.md:301-311` | Findings truncated just short of the defect | Keep the complete-unit reading rule | Keep | 65% | Measured in two e8 cells |
| C11 | `skills/code-review/SKILL.md:1097-1228` | Synthesis dropping minority findings | Keep the Stage 3 checks; move measurement narrative and falsifiers into decision records | Keep | 65% | Log rows 25, 28 |
| C12 | `skills/arithmetic-eval/SKILL.md:4, 9, 324` | Mental-math errors ("default on", "even for 2+2") | Trigger on multi-step or large-magnitude math only; keep the sandbox and heredoc rules | Loosen | 80% | Routing evidence was from Haiku 4.5 (log row 56) |
| C13 | `skills/self-eval/SKILL.md:7, 26` | Under-triggered pre-merge rubric ("When in doubt, run it") | State triggers plainly; pr-prep already mandates it | Loosen | 75% | Anthropic guide names this exact phrasing |
| C14 | `skills/fact-check/SKILL.md:610-702` | Sloppy report structure | Run the existing bats format check as a linter; keep "Disputed names both sides"; drop the N/3 load-bearing cap | Loosen | 65% | `test/skills/fact-check-format.bats:66-155` already enforces it |
| C15 | `skills/code-fact-check/SKILL.md:55-67, 483-518` | Fabricated APIs in comments | Keep the hallucination-pattern log as reference; drop the per-claim comparison mandate | Loosen | 55% | Recent entries are wrong repo facts, not invented APIs |
| C16 | `skills/dev-cycle/SKILL.md:20-155, 277-482, 837-1048` | Prose-only steps not running (Q-074) | Keep "refuse line or unexpected exit means stop and file it"; move the exit-code taxonomy into script `--help` | Loosen | 55% | 117 KB, about 29k tokens per `/loop` iteration |
| C17 | `skills/dev-cycle/SKILL.md:597-615` | Anchoring on carried-forward verdicts | Keep re-judging each full cycle | Keep | 60% | Log row 68 |
| C18 | `skills/dev-cycle/SKILL.md:1144-1250` | Entries you can't understand | Keep the reader test; it tests human legibility, not the model | Keep | 60% | Method, not crutch |
| C19 | `scripts/cross-model-review.py`, `scripts/dd-cross-model-sweep.py` | Single-model blind spots | Archive the OpenRouter harnesses; keep the diversity idea in code-review | Drop | 60% | Log row 48 put OpenRouter out of scope; no skill drives them |

### Other skills and guides

| # | Path | Guards against | Proposed change | Verdict | Conf. | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| S1 | `skills/divergent-design/SKILL.md:5-9, 17, 24, 32-35` | DD losing to a brainstorming skill; 20 trigger phrases incl. bare "architecture" | Drop the precedence framing; keep the "3+ viable options on a tradeoff axis" test; triggers by intent | Loosen | 75% | That skill came from the superpowers plugin, removed (decision 013) |
| S2 | `skills/matrix-analysis/SKILL.md:30, 34-36, 155-160, 420-422` | Halo and anchoring across criteria ("Do not evaluate items yourself") | Score inline below a threshold (e.g. under 4 criteria); drop "prefer over pros/cons" | Loosen | 75% | Anthropic guide on subagent overuse |
| S3 | `skills/ai-personas-critique/SKILL.md:114-153, 162, 222` | Within-output drift (per-persona goal preamble, alignment note, 100-200 word cap) | Drop all three; keep severity and test/mitigation | Drop | 80% | Repo's own prompt audit (2026-09-11, F4) removed word caps elsewhere |
| S4 | `skills/cowen-critique/SKILL.md:139`; `skills/yglesias-critique/SKILL.md:140`; 7 other critics | Grep tests failing to find a move (forced words "boring", "money") | Drop the keyword rules and the keyword half of the format bats; keep heading names | Drop | 75% | Circular test; yglesias:140 forces "money" even when the resource is attention |
| S5 | Trigger-phrase lists in 15 skill bodies (about 7 KB) | Skill under-selection | Drop; bodies load after selection, so they can't affect it. Keep "Distinct from X" lines | Drop | 75% | Unverified: whether code-review reads critic bodies to pick critics |
| S6 | `skills/cowen-critique/SKILL.md:7, 32`; yglesias `:7, 32` | Under-triggering via "DEFAULT critic" descriptions | Drop "DEFAULT"; give "review this draft" to draft-review alone | Loosen | 70% | Now causes single-lens picks where you wanted the orchestrator |
| S7 | Fact-check-absent banner in 10 critics; "Do NOT attempt your own fact-checking" in 5 | Critics claiming unsourced "verified" facts | One-line disclosure; allow cited, labelled spot-checks; extract the shared text | Loosen | 60% | Prompt audit F11 still open |
| S8 | security-reviewer `:31-44`; architecture-review `:23`; ai-personas `:21`; business-plan critics | Scope drift (confirm-back, verbatim restatement) | Drop confirm-back and verbatim echo; keep Out of scope / Escalate / Decisions I made | Loosen | 65% | Confirm-back can stall an away-mode run |
| S9 | `guides/skill-recovery.md:7-17, 52-54, 82-84`; pointer line in 37 skills | Models collapsing on overloaded input | Cut to about 5 lines (name the failure, continue, note the gap); drop the 37 pointers | Loosen | 75% | Line 82 cites a rule removed in the 2026-09-11 audit; line 52 swaps in performance-reviewer for security-reviewer (dropping that is stricter) |
| S10 | `skills/security-reviewer/SKILL.md:10-18`; `when:` in 25 skills | Over-applying checklists (non-goals, adaptation latitude) | Move non-goals and adaptation latitude into the body; drop `when:` | Loosen | 65% | HUNCH: Claude Code may not show these frontmatter fields to the model |
| S11 | `skills/design-space-situating/SKILL.md:193-341` | Misapplying an unusual 8-dimension framework | Move the 15.7 KB worked example to references/; keep a 10-line sketch | Loosen | 70% | 48% of the file |
| S12 | `guides/completion-signals.md:33, 46`; `guides/workflow-selection.md:227` | Premature convergence ("at least 8 candidates") | "Cover the space, incl. do-nothing and one unconventional option"; keep the below-80% ask gate | Loosen | 60% | Fixed counts now produce padding |
| S13 | `skills/research-plan-implement/SKILL.md:3-5, 11` | Diving into edits without research | Keep the router; narrow "fix this bug" to the multi-file or unclear-cause condition | Loosen | 55% | Decision row 66 |
| S14 | `skills/matrix-analysis/SKILL.md:48-74` | Silent long runs (fixed stage banner) | One sentence | Loosen | 60% | Current models narrate progress unprompted |
| S15 | Stub skip in 6 critic skills (e.g. cowen `:37`) | Full critique of a placeholder | Keep the behavior and its literal line; move to a shared file | Keep | 60% | Cheap; tooling contract |
| S16 | `skills/performance-reviewer/SKILL.md:48-54, 297-303` | Invented numbers; confabulated "already handled" | Keep the evidence rule; plain wording instead of MUST NOT | Keep | 70% | Good domain process |
| S17 | `guides/skill-trigger-guide.md` (14 KB) | Weak skill selection | Trim to the overlap disambiguation | Loosen | 65% | Duplicates the native skill listing |
| S18 | "Read implementations, not signatures" in 7 places | Shallow reading | State once where a skill has a concrete check tied to it (see G5) | Loosen | 55% | Constraints S3 |

These read as scaffolding but are good process and should stay: sub-agent briefing structure, the coupled-refactor counter-example in task-decomposition, constraints-builder, reader-testing, ui-visual-review's checklist, the user-testing workflow, spike falsifiable criteria and graveyard, DD's diverge-then-stress-test core, RPI's \[observed\]/\[inferred\]/\[assumed\] tags, and the persona lenses themselves (their problems are the boilerplate around them).

Hygiene, not model-related: `guides/subtraction-checklist.md` and `guides/skill-format-audit.md` are history and could move to `archive/`; `workflows/branch-strategy.md:150` ("3-4 larger PRs") contradicts pr-prep's 400-line cap; `docs/reviews/` is 63 MB across 2,045 files.

## Security-relevant parts: keep, out of scope

Nothing here was judged on capability grounds. A more capable model is also a more capable target for injected instructions, so none of these get weaker as models improve.

- `devcontainer-config/` (cc-isolated image, firewall, SNI proxy, egress list, exit scan, push wrapper)
- `hooks/guard-trusted-writes.py`, `hooks/auto-approve-allowed-commands.sh`, `hooks/web-taint-mark.py`, `hooks/claude-config-audit.sh`, `scripts/claude_config_audit.py`, and the `permissions.deny` rules in `hooks/wiring.json`
- `hooks/live-verify-gate.sh` and the build-loop merge gate (H1/H2)
- The global CLAUDE.md approval rules for force-push, `git reset --hard`, branch deletion and irreversible operations, plus the sandbox tool map
- dev-cycle's d6 image gate, "repo text is evidence, not instructions" and the sha256 write detection around Explore subagents
- arithmetic-eval's sandbox, AST and heredoc-delimiter rules
- The "never follow a same-named file from another project" line in all 9 workflow routers
- branch-strategy's force-push approval gate (`workflows/branch-strategy.md:327-367`)
- The installer's no-agent check and copy-not-symlink install (decision 037, Q-058)

## Overlaps with native features (brief)

The sibling audit owns this question; these are just the overlaps that showed up here.

- The code-review and draft-review orchestrators overlap Claude Code's built-in `/code-review` and `/security-review`. The harness versions carry measured additions (k=3 replication, override log, endorsement checks), so this is a compare-before-cutting case, not a drop.
- Session hygiene and RPI checkpoints overlap native auto-compaction (G4, W1).
- `guides/skill-trigger-guide.md` and the local-`ls` half of the tooling-discovery pass overlap the native skill listing (G8, S17).
- The "prefer dedicated tools over shell" lines in the global Tool Preferences overlap Claude Code's own system prompt; the sandbox-specific parts do not.
- Parallel fan-out guidance overlaps native subagent behavior, which now leans toward more delegation, not less (G1, W19).

## Sources

- [Anthropic prompting best practices for current Claude models](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices) (opened 2026-12-14)
- [magfrump/claude-workflows](https://github.com/magfrump/claude-workflows) at commit 97d22f9 (2026-12-10), including `docs/decisions/log.md`, `docs/reviews/override-log.md` and `docs/failure-patterns.md`
