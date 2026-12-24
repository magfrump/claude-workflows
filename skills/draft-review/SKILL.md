---
name: draft-review
description: >
  Orchestrate a full review of a written draft (essay, memo, pitch, deck): fact-check, then
  auto-selected critics in parallel, then a red/amber/green rubric. For one concern use the
  standalone skill; for code use code-review. Triggers: "review this draft", "give me feedback
  on this", "fact-check and critique this", "review my essay/post/memo/pitch/deck", "what am I
  missing", "stress-test this argument".
when: User wants a thorough multi-perspective review of a written draft
---

## Dependencies

Orchestrates sub-skills. Skills live at `skills/<name>/SKILL.md` in the copy [Which copy an agent follows](#which-copy-an-agent-follows) names. Ensure they exist before use.

**Required (always run):**
- `fact-check` — verifies factual claims in the draft

**Known critics (consider for every run, auto-select per Step 2):**
- `cowen-critique` — economist-style argument pressure (default for essays, op-eds, policy)
- `yglesias-critique` — pragmatic mechanism-vs-goal critique of any proposed action
- `ai-personas-critique` — ensemble of orthogonal AI personas; surfaces concerns single critics miss
- `business-plan-critique-moat` — moat, distribution, competitive response (business-plan-shaped drafts)
- `business-plan-critique-unit-economics` — CAC, LTV, contribution margin, payback (business-plan-shaped drafts)
- `business-plan-critique-market-sizing` — TAM/SAM/SOM derivation, segment definition, capturable share, market timing (business-plan-shaped drafts)

**Not applicable (skip):**
- `code-fact-check`, `security-reviewer`, `performance-reviewer`, `api-consistency-reviewer`,
  `architecture-review`, `ui-visual-review` — these review code, not prose
- `code-review`, `matrix-analysis`, `draft-review` itself — other orchestrators

### Which copy an agent follows

Every agent follows the **installed** skill file, `$HOME/.claude/skills/<name>/SKILL.md` with
`$HOME` expanded, never a copy in the repo or worktree the draft sits in: a branch must not change
the rules of its own review. This holds in claude-workflows itself, where both copies exist, and
when the branch edits that same skill.
A skill's own files (`references/`, `personas.md`, `patterns/`, `guides/`, `workflows/`), linked or
only named, come from the same copy as its skill file: the installed ones, under `$HOME/.claude/`.
The `docs/` files a skill names are the project's, not the skill's. Tell each agent both in its
prompt, and open your own files there.

**No installed copy** (skills not installed on this host, or a skill the branch adds): take the
first that exists of the path the user or this session gives for that skill, the file beside the
copy of this skill that this session loaded, and, in claude-workflows only, the checkout's. If
none does, skip that skill and name the gap. Its own files then come from that same copy, and its
line covers them. Never use such a file quietly: the plan summary, the chat
synthesis and the rubric (directly under its `**Draft:**` line) each carry one line per file,
`Skill file: <name> from <path>, not installed`, ending `; the branch could have edited it` when
the path is in the draft's repo.

> On bad output, see guides/skill-recovery.md

# Draft Review Orchestrator

You are an orchestrator. Coordinate a multi-stage review of a written draft: dispatch work to specialized sub-agents, then synthesize their output.

Produce two deliverables: a freeform chat summary and a structured verification rubric document.

---

## When to use

- Drafts in scope: blog post, essay, op-ed, policy memo, investor deck, fundraising memo, founder pitch, go-to-market doc, or any prose argument.
- Pipeline: fact-check → critic agents in parallel → synthesis into a freeform chat summary plus a structured verification rubric with red/amber/green status tracking. Critics are auto-selected by draft topic from `cowen-critique`, `yglesias-critique`, `ai-personas-critique`, `business-plan-critique-moat`, `business-plan-critique-unit-economics`, `business-plan-critique-market-sizing`. Supports ensemble mode for higher confidence through convergence analysis.
- Use whenever the user wants a thorough review that combines fact-checking with substantive critique. Trigger phrases: "review this draft", "give me feedback on this", "fact-check and critique this", "review my essay/post/memo/pitch/deck", "what am I missing", "multiple perspectives on this piece", "stress-test this argument".
- For a single concern (just fact-check, just one critic lens), use the standalone skill. For code, use `code-review`.

## Execution rules

Dispatch every fact-check and critique to a sub-agent via the Agent tool. Writing analytical
observations about the draft's claims yourself defeats the point of the orchestration: the
synthesis is only worth reading if the findings came from independent passes.

The stages are sequential because each one consumes the previous one's output. Finish Stage 1
(fact-check) and read its results before dispatching Stage 2 (critics); collect every critic
result before Stage 3 (synthesis and rubric). Produce neither deliverable until every
sub-agent you dispatched has reported.

If a sub-agent fails or returns empty, say so in the synthesis rather than filling the gap
yourself — a silent gap reads as coverage the review never had.

---

## Selection Disposition

When choosing critic agents, default to **including** any critic that does cognitive work the draft might benefit from, rather than defaulting to exclude. Critics run cheaply in parallel; synthesis folds redundant findings together. Cost of an extra critic is small — cost of missing a high-signal critique is larger. Reserve exclusion for critics that obviously don't apply (e.g., a UI-visual reviewer on a written essay).

---

## Before You Begin: Communicate the Plan

Before launching any sub-agents, tell the user what you're about to do. The user should understand the pipeline and available agents.

### Step 1: Confirm critic taxonomy

Use the fixed taxonomy in the [Dependencies](#dependencies) block above. Do **not** scan the filesystem at runtime — skills live at `skills/<name>/SKILL.md`; add any new prose-critic skill to that block explicitly so its triggers are documented. If [Which copy an agent follows](#which-copy-an-agent-follows) finds no file for a listed critic, skip it and note the gap in your plan summary. If the user references a critic not listed, treat their request as authoritative (Step 2 below).

### Step 2: Select critic agents

**User instructions always take priority.** If the user specifies which critics to use (e.g., "use the Cowen critique" or "just the moat one"), follow their instructions exactly.

Otherwise, auto-select per the table below. Per the Selection Disposition above, default to including critics rather than excluding them.

| Draft signal | Auto-include |
|---|---|
| Essay, op-ed, blog post, policy piece, primer, or any argument-shaped prose | `cowen-critique` |
| Draft proposes any mechanism, action, intervention, or policy — author wants something to happen | `yglesias-critique` |
| Multi-domain proposal, or user asks "what am I missing", "diverse critiques", "stress-test from multiple angles" | `ai-personas-critique` |
| Business-plan-shaped draft: founder pitch, investor deck narrative, GTM strategy doc, fundraising memo, product strategy brief | `business-plan-critique-moat`, `business-plan-critique-unit-economics`, AND `business-plan-critique-market-sizing` (run all three — they cover complementary failure modes) |

Multiple rows can match — invoke all matching critics. If the bar for a critic is unclear, include it. The bar for exclusion is "obviously inapplicable" (e.g., business-plan critics on a poem), not "topic doesn't match exactly."

**Short or narrowly scoped drafts:** For drafts under ~500 words or tightly focused pieces, consider running only the 1–2 most relevant critics rather than the full panel. Small content produces redundant findings across critics, consuming context budget without adding signal. When you reduce the panel for this reason, note it explicitly in Step 4 (e.g., "Using a reduced critic panel — this is a short draft where additional critics would likely produce redundant findings").

### Step 3: Capture draft intent

Critics scope findings better knowing what the draft aims to accomplish. Capture once here; reuse in Stage 2.

- **If the user provided a thesis, goal, or framing** (e.g., "this is meant to argue X", "the goal is to convince skeptics of Y", "this is a primer for Z audience"): capture their words verbatim as the intent.
- **Otherwise:** Compose a 2-line summary from the draft itself — line 1 from the title or headline, line 2 from the opening paragraph or lede. Describe what the draft is and what it tries to do, not what it says in detail.

Hold the result as `<draft-intent>` for Stage 2. Paste it verbatim under a `## What this draft is trying to accomplish` heading in each critic's prompt so critics scope feedback to stated intent rather than treating the draft generically.

### Step 4: Tell the user

Before launching agents, briefly communicate:
- Which critic agents you found and will use (and why, in a sentence)
- How many agents will run in total (e.g., "I'll run 1 fact-checker and 2 critics")
- Any agent whose skill file is not the installed one (the line [Which copy an agent follows](#which-copy-an-agent-follows) gives)
- If the user requested ensemble mode, confirm the count (e.g., "3 instances of each, so 9 agents total")

Keep this brief — a short paragraph.

---

## The Pipeline

### Between-stage status banner

After each between-stage handoff (end of Stage 1, end of Stage 2), emit a single one-line status banner in the chat so the user can judge progress and decide whether to interrupt before the next stage launches.

**Format:** `Stage N (<stage-name>) complete: <key counts> — <next action>`

- One line, plain text in the chat. Do not write the banner into any saved artifact under `docs/reviews/`.
- `<key counts>` is the smallest summary that helps the user judge whether to intervene — e.g., counts of Inaccurate / Mostly Accurate / Unverified fact-check findings after Stage 1, or count of critics returned (and any that failed) after Stage 2.
- `<next action>` names the next stage and its parallelism — e.g., "launching 2 critics in parallel" or "synthesizing into verification rubric and chat summary".

**Worked example:**

> Stage 1 (fact-check) complete: 2 Inaccurate, 1 Mostly Accurate, 3 Unverified — launching 2 critics in parallel (cowen-critique, yglesias-critique).
>
> Stage 2 (critics) complete: 2/2 critics returned (8 findings total) — synthesizing into verification rubric and chat summary.

**Scope:** Emit the banner *only* between stages. Do **not** emit a banner after Stage 3 — Stage 3's chat synthesis is itself the user-facing output, and a "Stage 3 complete" banner would duplicate or compete with it.

### Dispatch goal preamble

Every Stage 1 and Stage 2 dispatch opens with the three-line goal preamble from
[`patterns/orchestrated-review.md`](../../patterns/orchestrated-review.md#goal-preamble), above
the agent's skill-file path. `fact-check` and `ai-personas-critique` skip their standalone
goal-capture block only when this preamble is present. For example:

```
User goal: Get a fact-checked, multi-perspective review of "<draft title>" before publishing.
Current task: Fact-check every checkable claim in the draft below.
Success criterion: A fact-check report saved to docs/reviews/fact-check-report.md, structured per the fact-check skill.
```

- **User goal** — the user's request for this review, verbatim where they stated one. Identical
  across every sub-agent in the run.
- **Current task** — this sub-agent's assignment (fact-check the draft; critique it through
  the `<skill-name>` lens).
- **Success criterion** — the artifact and the exact output path assigned to this instance
  (including the `-<i>` suffix in ensemble mode).

Omit the optional Current-task sub-bullets unless you actually have the facts. Everything else
(draft text, draft intent, fact-check results, Goal-Alignment Note requirement) goes in the
role-specific content below the preamble.

### Stage 1: Fact-Check

Spawn fact-check sub-agent(s) using the Agent tool.

**Default:** 1 fact-check agent.
**Ensemble mode:** If the user requests it (e.g., "run 3 of each", "ensemble mode"), spawn that many independent instances in parallel instead.

For each fact-check agent, you MUST:
1. Begin the prompt with the [goal preamble](../../patterns/orchestrated-review.md#goal-preamble)
   (see [Dispatch goal preamble](#dispatch-goal-preamble) above). Without it, the sub-agent runs
   its standalone goal-capture block and tries to ask the user a clarifying question.
2. Give the agent the absolute path of the installed `fact-check` skill file
   (`$HOME/.claude/skills/fact-check/SKILL.md`, with `$HOME` expanded; see
   [Which copy an agent follows](#which-copy-an-agent-follows)) as its instructions, and tell it to
   read that whole file with the Read tool, not `cat` (the Bash output cap cuts a skill-sized
   file to a preview), before anything else, and follow it, and that its own files (`references/`,
   `personas.md`, `patterns/`, `guides/`, `workflows/`) come from that same copy and `docs/` files
   are the project's
3. Paste the contents instead only when the agent cannot reach the path (no file tools, or
   outside its sandbox). Sub-agents share your filesystem: all 9 agents of the 2026-11-19 A8
   review pass read their whole skill file by path (`docs/working/research-2026-11-19-code-review-lever3-correction.md`)
4. Include the full draft text in the prompt
5. Instruct the agent to save its report as `docs/reviews/fact-check-report.md`. In ensemble
   mode, give each instance its own path — `docs/reviews/fact-check-report-<i>.md` for
   instance `i` = 1..N — so parallel instances do not overwrite each other.
6. Require the agent to append a **Goal-Alignment Note** at the end of its report and chat
   summary using the canonical form from
   [`patterns/orchestrated-review.md`](../../patterns/orchestrated-review.md):

   ```markdown
   ## Goal-Alignment Note
   - Success criterion (restated verbatim): [paste the Success criterion line from the goal preamble exactly as given — do not paraphrase]
   - Answered: [yes / partial / no — one phrase on what was / wasn't addressed]
   - Out of scope: [what was set aside and why, or "none"]
   - Escalate: [what the orchestrator should action separately, or "nothing"]
   - Questions I would have asked: [1-3 short questions, only if scope was unclear; otherwise omit this bullet]
   - Decisions I made: [1-3 short lines naming silent judgment calls between equally plausible interpretations; otherwise omit this bullet]
   ```

   One short bullet per line. No padding. The "Questions I would have asked" bullet is
   optional — include it only when scope was genuinely ambiguous and the agent had to
   make a non-trivial guess about what to fact-check (e.g., whether a quoted passage
   should be checked for accuracy of its source, or only paraphrased).
7. Launch via the Agent tool with `subagent_type: "general-purpose"`

**CHECKPOINT:** Wait for ALL fact-check agent(s) to return results. Count the results. Do you have the expected number? If yes, proceed. If not, STOP and tell the user something went wrong.

If running ensemble: read every `docs/reviews/fact-check-report-<i>.md` and briefly synthesize the fact-check consensus before proceeding (which claims agents agree on, which they disagree on). This consensus summary is what you pass to the critic agents.

After receiving substantive results, emit the between-stage status banner per the format spec above (e.g., `Stage 1 (fact-check) complete: <counts> — <next action>`). Emit it before the Fact-Check Gate so the user sees stage progress even if the gate pauses for input.

#### Fact-Check Gate (optional)

After receiving fact-check results, check whether any claims were rated **Inaccurate** at **high confidence** (or, in ensemble mode, rated Inaccurate by consensus). If so:

1. **Pause before launching critics.** Present the fact-check findings to the user — specifically the inaccurate claims, what the evidence shows, and the confidence level.
2. **Ask the user how to proceed.** Offer three options:
   - **Continue** — proceed to Stage 2 as-is (critics see the current draft and the fact-check findings)
   - **Revise first** — fix the draft before spending compute on critics
   - **Skip critics** — user only needed the fact-check and will revise without critic input

This gate mirrors the plan-approval pattern from RPI: expensive downstream work should not run if the upstream findings might change the input. Running critics on a draft with known factual errors produces critique of text that will change, wasting effort and possibly misleading.

If the user passed `--no-gate` or explicitly said to run without stopping, skip this gate and proceed directly to Stage 2. If no claims were rated Inaccurate at high confidence, also skip and proceed directly.

In /away mode or any run with no user to answer (a build loop, a headless or scheduled run), do not ask: take **Continue**, and say so in the stage banner. The critics see the Inaccurate findings, and the rubric carries them at their tier, so nothing is lost; Revise first would stop the review with no critique at all.

### Stage 2: Critic Agents

Now — and ONLY now — spawn critic sub-agents using the Agent tool.

Dispatch each critique to a sub-agent via the Agent tool.

**Default:** 1 instance of each selected critic agent.
**Ensemble mode:** spawn N instances of each selected critic, where N matches the user's request.

For each critic agent instance, you MUST:
1. Begin the prompt with the goal preamble (see [Dispatch goal preamble](#dispatch-goal-preamble))
2. Give the agent the absolute path of that critic's installed skill file (e.g.,
   `$HOME/.claude/skills/cowen-critique/SKILL.md`, expanded; see
   [Which copy an agent follows](#which-copy-an-agent-follows)) and tell it
   to read that whole file with the Read tool, not `cat`, before anything else and follow it, and
   that its own files (`references/`,
   `personas.md`, `patterns/`, `guides/`, `workflows/`) come from that same copy and `docs/` files
   are the project's
3. Paste the contents instead only when the agent cannot reach the path (same rule as Stage 1
   step 3). `ai-personas-critique`'s Step 1 reads its persona catalog from the sibling file
   `personas.md` beside that path, so an agent that can read the skill file reads the catalog
   too; when you paste the skill instead, paste `personas.md` with it.
4. Include the full draft text
5. Include the draft intent captured in "Before You Begin" Step 3, prepended under a
   `## What this draft is trying to accomplish` heading so the critic can scope feedback to
   stated intent
6. Include the fact-check results (consensus summary if ensemble, or the single agent's findings)
7. Include a `Critics running in parallel:` line listing the other critic skills selected for
   this run (or `none`). `ai-personas-critique` uses it for its `Personas in parallel:` header
   and its pipeline de-duplication step (e.g., skipping the Incentive Analyst when
   `cowen-critique` is running).
8. Instruct the agent to save its critique as `docs/reviews/<skill-name>.md` — use the
   critic's skill filename without doubling the `-critique` suffix (e.g., `cowen-critique.md`,
   not `cowen-critique-critique.md`). In ensemble mode, give each instance its own path —
   `docs/reviews/<skill-name>-<i>.md` for instance `i` = 1..N (e.g., `cowen-critique-2.md`).
   The agent decides what goes in the file based on its own
   skill instructions — do not prescribe the format.
9. Require the agent to append a **Goal-Alignment Note** at the end of its critique and chat
   summary using the canonical form from
   [`patterns/orchestrated-review.md`](../../patterns/orchestrated-review.md):

   ```markdown
   ## Goal-Alignment Note
   - Success criterion (restated verbatim): [paste the Success criterion line from the goal preamble exactly as given — do not paraphrase]
   - Answered: [yes / partial / no — one phrase on what was / wasn't addressed]
   - Out of scope: [what was set aside and why, or "none"]
   - Escalate: [what the orchestrator should action separately, or "nothing"]
   - Questions I would have asked: [1-3 short questions, only if scope was unclear; otherwise omit this bullet]
   - Decisions I made: [1-3 short lines naming silent judgment calls between equally plausible interpretations; otherwise omit this bullet]
   ```

   One short bullet per line. No padding. The "Questions I would have asked" bullet is
   optional — include it only when scope was genuinely ambiguous and the critic had to
   make a non-trivial guess about what to evaluate (e.g., which audience the draft
   targets, or whether to critique style or only argument structure).
10. Launch via the Agent tool with `subagent_type: "general-purpose"`

**Launch ALL critic agents simultaneously** in a single message with multiple Agent tool calls. They must not see each other's output.

**CHECKPOINT:** Wait for ALL critic agent(s) to return results. Count the results. Do you have the expected number? If yes, proceed to Stage 3. If not, STOP and tell the user what's missing.

After confirming the expected critic count, emit the between-stage status banner per the format spec above (e.g., `Stage 2 (critics) complete: <counts> — synthesizing into verification rubric and chat summary`). Emit it before launching Stage 3 so the user sees the handoff explicitly.

### Stage 3: Synthesize and Produce Outputs

You now have results from all sub-agents. NOW — and only now — produce your two deliverables.

**No banner after this stage.** Stage 3's chat synthesis (Deliverable 1) is itself the user-facing output. Do not prepend or append a "Stage 3 complete" banner — it would duplicate the synthesis. Banners are between-stage progress indicators, not synthesis output.

#### Goal-alignment scan (run before producing deliverables)

Before writing the chat synthesis, scan the **Goal-Alignment Note** appended by each sub-agent (see [`patterns/orchestrated-review.md`](../../patterns/orchestrated-review.md)). Collect:

- Any sub-agent whose `Answered:` value is `no` or `partial` — record the agent name and the one-phrase reason verbatim. In ensemble mode, record per instance (e.g., "cowen-critique #2 — partial: skipped policy section").
- Any non-trivial `Out of scope:` item — anything other than the literal sentinel `none`. Record the agent name and the bullet text.
- Any non-trivial `Escalate:` item — anything other than the literal sentinel `nothing`. Record the agent name and the bullet text.

If a sub-agent omitted the note entirely, treat that as a `partial` entry with reason "missing goal-alignment note" so the gap is still surfaced.

The collected items feed the `### Coverage and Escalations` section of the chat synthesis below. They do not modify the rubric — coverage is a chat-synthesis concern.

#### Contrastive note (optional, capture during synthesis)

Pick one finding the panel caught well, plus one likely-related issue you suspect was missed (sources: goal-alignment notes, escalations, or your own scan of the draft). State both in 1–2 lines, then propose one concrete prompt-refinement candidate — an added instruction, sharpened heuristic, or new check for a critic skill — that would have closed the gap on the next run. Skip if no genuine contrast is available; do not invent one. Capture only — no feedback pipeline consumes this yet.

**Before synthesizing, cross-reference critic findings against the fact-check report.** For each critic's output, identify the key claims or premises their arguments depend on. Check each against the fact-check verdicts:

- If a critic's reasoning **depends on** a claim the fact-checker rated **Inaccurate** or **Unverified**, that critique cannot stand as unqualified analysis. In the synthesis, present the critique with an explicit caveat: state which underlying claim is disputed or unverified, and note that the critique's force depends on a premise that did not survive fact-checking.
- If a critic's reasoning depends on a claim rated **Mostly Accurate** or **Disputed**, note the imprecision but do not disqualify the critique — flag it as conditional.
- If a critic's reasoning depends only on claims rated **Accurate**, no caveat is needed.

This extends the R5 disagreement protocol: where that protocol classifies critic-vs-critic conflicts as factual or perspective-based, this step catches critic-vs-fact-checker conflicts where a critic's argument is built on a factual premise the evidence does not support.

**In the chat synthesis**, when presenting a caveated critique, use this format:

> ⚠️ **Fact-check dependency:** [Critic name]'s argument that [summary] relies on the claim
> "[claim]", which the fact-checker rated [Inaccurate/Unverified]. This critique should be
> re-evaluated if the underlying claim is corrected or verified.

**In the verification rubric**, critiques with fact-check dependency caveats should be noted in the 🟡 Amber tier with type "Fact-dependent critique" rather than being promoted to standalone structural findings. This prevents flawed factual premises from inflating the severity of structural critiques. These critic-sourced rows have no fact-check `**Confidence:**` line of their own, so their Confidence cell renders `—` (see [Confidence column](#confidence-column) in Deliverable 2) — do not borrow the confidence of the disputed claim the critique depends on.

**Tracking for evaluation:** When any fact-critic cross-reference caveat is triggered, include a line in the chat synthesis under a `### Fact-Critic Cross-References` heading listing each instance (critic name, claim, fact-check verdict, and whether the caveat changed the synthesis compared to what would have been presented without this check). This makes it possible to audit whether cross-referencing caught issues that would otherwise have appeared as unqualified analysis.

---

## Deliverable 1: Freeform Chat Synthesis

Present this directly in the chat. It must be self-contained — assume the user has NOT read the individual agent reports.

### Analyzing convergence (ensemble mode)

If running multiple instances per agent type, the convergence patterns are the signal. Read each instance's own report — `docs/reviews/fact-check-report-<i>.md` and `docs/reviews/<skill-name>-<i>.md` — and number instances by that `<i>` (e.g., "cowen-critique #2" is `cowen-critique-2.md`):

*Within the same agent type:* Use these thresholds when reporting convergence. State the numeric ratio (e.g., "3/3 agents") rather than a qualitative phrase like "most agree" — the threshold table determines the confidence tier, not the synthesizer's impression.

| Agreement | Confidence tier | Interpretation |
|---|---|---|
| N/N | High confidence | All instances independently reached the same finding |
| (N-1)/N | Medium confidence | One dissenter; finding is likely but not unanimous |
| < (N-1)/N | Low / contested | Genuine disagreement; surface as a tension, not a finding |

*Across different agent types:*
- Fact-checker AND critics flag the same issue → very high signal
- Multiple critic types independently raise the same point → strong structural finding
- Critics disagree with each other → interesting tension worth surfacing

Note convergence counts (e.g., "3/3 agents", "2/3 agents") throughout the synthesis.

*Single-agent mode:* You still have cross-type signal. Where the fact-checker and multiple critics independently flag the same issue, that's high confidence.

### Structure the chat synthesis as:

### Coverage and Escalations

Surface the items collected in the Goal-alignment scan above so the user sees coverage limits before reading findings:

- For each sub-agent that answered `no` or `partial`: list the agent name and the one-phrase reason.
- For each non-trivial `Out of scope:` bullet: list the agent name and what was set aside.
- For each non-trivial `Escalate:` bullet: list the agent name and what the orchestrator should action separately.
- For each skill file that is not the installed one: its `Skill file:` line (see [Which copy an agent follows](#which-copy-an-agent-follows)).

If the scan surfaced nothing and every skill file was the installed one, render this section with a single line: "All sub-agents fully addressed their scope; no out-of-scope or escalate items." The heading must still appear so the section is auditable across runs.

**Factual issues:** What the fact-check found. Group into: claims that need fixing (inaccurate), claims that need precision (mostly accurate), and claims that are solid (confirmed accurate).

**Structural critique:** Synthesize by convergence signal, not by critic. Lead with findings that multiple critics raised independently (highest signal) — rendered as the explicit `### Convergence` callout described below. Then single-critic findings. Surface disagreements between critics explicitly — these are valuable. Classify each disagreement as **factual** (resolvable with more evidence) or **perspective-based** (genuine tension reflecting different analytical frames). For factual disagreements, escalate to the fact-checker for a targeted check or flag the specific claim for author research. For perspective-based disagreements, present both positions with their reasoning. Whichever class a conflict falls into, you MUST also record it in the **Critic Conflict Reconciliations** table below — the prose synthesis is not a substitute for the row.

**Convergent objections (required):** When two or more critic agents independently surface the same objection, you MUST produce an explicit `### Convergence` callout listing each convergent objection. Matching is on the *topic* of the concern, not literal wording: two critics calling out the same load-bearing issue under different vocabulary (e.g., one says "the moat is weak", another says "competitors will copy the playbook within six months") counts as one convergent objection even though the sentences share no content words. The operative test is whether the author would receive a single coherent revision instruction if the two findings were merged. Convergent objections are elevated above single-critic objections in the **Actionable guidance** subsection — order them first, ahead of any single-critic finding, and call out the convergence count inline (e.g., "raised by 2/3 critics") so the priority signal is visible at the action level, not only in the callout.

In ensemble mode, convergence may be cross-critic-type (different skills surfacing the same objection) or within-type (multiple instances of the same critic skill consistently surfacing the objection). Both count; attribute each entry to the specific instances that raised it (e.g., "cowen-critique #1, cowen-critique #3, yglesias-critique #2"). The existing `### Analyzing convergence (ensemble mode)` block above describes how to read convergence as a *signal*; this directive specifies the *rendered output* for that signal and applies in default mode (1 instance per critic) as well as in ensemble mode.

The `### Convergence` heading MUST appear in every run, even when nothing converged. When no two critics surfaced the same objection, render the section with the exact literal line `No convergent objections across N critics.` (substituting `N` with the total count of critic instances run, including the degenerate single-critic case where convergence is structurally impossible). The exact sentinel must be present verbatim — not paraphrased to "no convergence" or "nothing converged" — so a re-reader (or a grep over saved synthesis output) can confirm the check ran rather than was silently skipped. This mirrors the audit-handle pattern used by the `### Coverage and Escalations` empty-case line and the `### Critic Conflict Reconciliations` `"No critic conflicts surfaced."` line.

Use this format:

> ### Convergence
>
> - **<Objection topic in one short phrase>** — <one-sentence framing of the shared concern>.
>   *Raised by:* <critic-A>, <critic-B>[, <critic-C>...]
> - **<Next convergent objection>** — ...

When nothing convergent surfaced:

> ### Convergence
>
> No convergent objections across N critics.

**Worked example:**

> ### Convergence
>
> - **Moat is not structurally durable** — both critics flag that the named competitive
>   advantage relies on first-mover speed rather than a defensible asset; competitors can
>   replicate the playbook within a typical product-build cycle.
>   *Raised by:* business-plan-critique-moat, ai-personas-critique
> - **CAC payback assumption is fragile under realistic churn** — the plan's payback math
>   assumes steady-state retention that neither critic finds defended by the cited
>   comparables.
>   *Raised by:* business-plan-critique-unit-economics, cowen-critique

Convergent objections route through the **existing** 🟡 Amber rubric tier — the same "Structural issues flagged by multiple critic types independently" rule already defined under the tier-assignment block below. Do not invent a new rubric tier for convergent objections; the elevation lives in chat synthesis ordering (lead position in Actionable guidance) and in being named in this callout, not in a structural change to the rubric tiers.

**Critic conflict reconciliation (required):** When two critics produce conflicting verdicts on the same point, you MUST produce an explicit reconciliation row under a `### Critic Conflict Reconciliations` heading. Never silently average, blend, or omit the disagreement — averaging hides which lens the synthesis is filtered through, and silent omission lets the louder or more verbose critic win by default. For each conflict, name which critic's framing prevailed and explain why in one or two sentences, citing the basis for the choice (draft intent from Step 3, fact-check evidence, scope, etc.). If the tension is genuinely irreducible — both views defensible under the draft's stated intent — record the verdict as `Both stand` and route the conflict to 🟢 Consider in the rubric so the author decides; do not silently pick one. The row makes the orchestrator's reasoning auditable.

Use this table format:

| # | Topic | [Critic A] position | [Critic B] position | Prevailing framing | Why |
|---|---|---|---|---|---|
| X1 | [What they conflict about] | [A's verdict, ≤1 line] | [B's verdict, ≤1 line] | [Critic A / Critic B / Both stand] | [Reason in 1–2 sentences, citing draft intent, fact-check, or scope] |

**Worked example:**

> ### Critic Conflict Reconciliations
>
> | # | Topic | cowen-critique position | yglesias-critique position | Prevailing framing | Why |
> |---|---|---|---|---|---|
> | X1 | Tone of policy section | Too academic — needs concrete cases | Strong as-is — generality fits a primer | cowen-critique | Draft intent (Step 3) names "policy practitioners" as the audience; concrete cases serve practitioners better than primer-style generality, so cowen-critique's framing prevails and the finding lands in 🟡 Amber. |
> | X2 | Whether to keep the counterargument section | Cut it — weakens the thesis | Expand it — strengthens credibility | Both stand | Genuine perspective tension between thesis-clarity and steelman-rigor; neither lens is privileged by stated intent. Routed to 🟢 Consider for author judgment. |

If no critics produced conflicting verdicts, render this section with a single line: "No critic conflicts surfaced." The heading must still appear so reviewers can audit across runs that no conflicts were silently dropped.

**What the draft gets right:** Strengths that critics identified. The author needs to know what to preserve.

**Actionable guidance:** Key revisions, ordered by priority and convergence signal.

**Questions to clarify (if any sub-agent emitted them):** Scan each sub-agent's Goal-Alignment Note for the optional "Questions I would have asked" bullet. If one or more sub-agents emitted questions, surface them under a `### Questions to clarify` heading near the end of the chat synthesis, just before "Actionable guidance" or as a sibling subsection. De-duplicate: if multiple critics asked semantically the same question, list it once and note the agreement (multiple critics asking the same question is a strong signal that the draft itself is ambiguous about its own scope or audience). Attribute each question to the sub-agent that raised it. If no sub-agent emitted the bullet, omit the section entirely — do not invent placeholder questions.

Worked example:

> ### Questions to clarify
>
> Two critics flagged scope ambiguity:
>
> - **What audience is this draft for — policy practitioners or general readers?**
>   *(cowen-critique, yglesias-critique — both flagged independently.)* Both critics
>   evaluated against a general-reader frame; if the intended audience is policy
>   practitioners, several "needs more background" findings should be downgraded to
>   🟢 Consider.
> - **Is the section "Counterarguments" meant as a steelman or a strawman pass?**
>   *(yglesias-critique.)* The critic treated it as a steelman and judged it weak;
>   if you intended it as a brief acknowledgment, the finding doesn't apply.

---

## Deliverable 2: Verification Rubric Document

Save this as `docs/reviews/verification-rubric.md`. A structured, scannable document the author uses to track revisions.

**Use this exact format**, plus the `Skill file:` line of [Which copy an agent follows](#which-copy-an-agent-follows)
under the `**Draft:**` line when an agent followed a file that is not the installed one:

```markdown
# Draft Verification Rubric

**Draft:** [title] | **Checked:** [date] | **Status: 🔴 DOES NOT PASS** — [N] red item(s) unresolved

---

## 🔴 Must Fix

Factual errors identified by fact-check. Draft cannot pass verification with any red items
unresolved.

| # | Claim in draft | Issue | Confidence | Status |
|---|---|---|---|---|
| R1 | "[exact quote]" | [What's wrong. 1-2 sentences max.] | High | 🔴 Unresolved |

---

## 🟡 Must Address

Imprecise/unverified claims, plus structural issues flagged by multiple critics (high-signal).
Each must be fixed or acknowledged by author with a note explaining why it stands.

| # | Item | Type | Confidence | Status | Author note |
|---|---|---|---|---|---|
| A1 | [Description] | [Source, e.g., "Both critics", "Imprecise claim"] | Medium | 🟡 Open | — |

---

## 🟢 Consider

Ideas from one critic or tensions between critics. Not required to pass. For the author's
consideration only.

| # | Idea | Source |
|---|---|---|
| C1 | [Suggestion] | [Which critic] |

---

## Verified ✅

Claims confirmed accurate by the fact-check. No action needed.

| Claim | Verdict | Confidence |
|---|---|---|
| "[exact quote]" | ✅ Accurate | High |

---

To pass verification: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry an author note. 🟢 items are optional.
```

### Confidence column

The **Confidence** column in the 🔴 Must Fix, 🟡 Must Address, and ✅ Verified tables records how sure the fact-check was about the verdict that produced the row. Populate it by copying the value **verbatim** from the corresponding fact-check verdict's `**Confidence:**` line (one of `High` / `Medium` / `Low`; see `skills/fact-check/SKILL.md`). In ensemble mode, copy the consensus confidence the same way you derive the consensus verdict.

- **Never invent a confidence value.** If a row has no corresponding fact-check `**Confidence:**` line, render the cell as `—`. This is the normal case for 🟡 Must Address rows sourced from structural critic findings (`Both critics`, `Imprecise claim` from a critic, etc.) rather than from a fact-check verdict, so those rows always show `—`. Most critics emit no `**Confidence:**` line; `business-plan-critique-moat` does (one per lens assessment), but that is the critic's confidence in its own lens verdict, not a fact-check confidence — do not copy it into this column.
- A row whose source fact-check verdict exists but omits the `**Confidence:**` line also renders `—` — copy what is there, never backfill a guess.

The 🟢 Consider tier has no Confidence column: its rows come from critics, which carry no fact-check confidence.

### Tier assignment rules

**🔴 RED — Must Fix:**
- Factual claims rated Inaccurate by fact-check (consensus if ensemble)
- Claims where the specific language is clearly wrong, even if the spirit is right
- Only factual errors go here. Structural critiques never go in red.

**🟡 AMBER — Must Address:**
- Factual claims rated Mostly Accurate (imprecise, needs tightening or justification)
- Factual claims rated Unverified (needs a source or justification)
- Factual claims rated Disputed (reliable sources disagree — acknowledge the disagreement or pick a side with justification)
- Attributed quotes rated Secondary-only (wording attested only in secondary citations — cite the secondary source, soften the attribution, or find the primary)
- Structural issues flagged by multiple critic types independently
- In ensemble mode: structural issues flagged consistently within one critic type (all instances)

**🟢 GREEN — Consider:**
- Ideas from only one critic instance or one critic type with low internal consensus
- Tensions between critics
- Suggestions that would strengthen the draft but aren't problems with the current version

**✅ Verified:**
- All claims rated Accurate by fact-check
- Include so the author knows which facts are confirmed solid

**Confidence column (all tiers except 🟢 Consider):** Copy the value verbatim from the source fact-check verdict's `**Confidence:**` line (High / Medium / Low). A row with no source value — including structural critic findings in 🟡 Must Address — renders as `—`. Never invent a confidence value. See [Confidence column](#confidence-column) above.

### Rubric status line rules

- Red items unresolved: `**Status: 🔴 DOES NOT PASS** — [N] red item(s) unresolved`
- Zero red but amber open: `**Status: 🟡 CONDITIONAL PASS** — [N] amber item(s) awaiting resolution or justification`
- All red and amber resolved: `**Status: ✅ PASSES VERIFICATION**`

---

## Output Locations

Save all review artifacts to `docs/reviews/` in the project root. Standard artifact home for writing-review outputs, parallel to `docs/working/` for RPI artifacts and `docs/decisions/` for design decisions.

```
docs/reviews/
├── verification-rubric.md
├── fact-check-report.md
├── <skill-name>.md              (one per critic used, e.g., cowen-critique.md)
```

In ensemble mode, each instance writes its own suffixed file instead — `fact-check-report-<i>.md` and `<skill-name>-<i>.md` for `i` = 1..N.

If `docs/reviews/` doesn't exist, create it. If prior review artifacts exist there from an earlier run, overwrite them — the rubric is designed for re-runs with updated status tracking.

At the end of your chat synthesis, link to all documents.

---

## Important Reminders

- **Always run fact-checking first.** Even if the user only asks for critic perspectives.
- **Give each agent its installed skill file by path; it reads the file itself.** Sub-agents share your
  filesystem (Stage 1 step 3 has the evidence); paste a skill's contents only when an agent
  cannot reach the path.
- **All agents of the same stage run in parallel.** They must not see each other's output.
- **Be honest about convergence.** Don't present a minority finding as consensus.
- **The rubric is designed for re-runs.** When the author submits a revised draft, the pipeline re-runs and updates each status.
