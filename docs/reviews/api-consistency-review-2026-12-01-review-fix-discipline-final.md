# API Consistency Review — feat/review-fix-discipline (final confirming pass, iteration 3 of 3)

**Scope:** full branch, `git diff main...HEAD` (main 1ef81488 … HEAD d9d796c5), self-read. Public surface = the contract the workflow and skill text give agents running the review-fix loop and the code-review skill: rule names, anchors, tier vocabulary, exit rules, which document owns which rule.
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report-review-fix-discipline-final.md` (k=3 merged); brief `git show 1ef81488:docs/working/briefs/2026-12-01-review-fix-discipline.md`; rubric `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md` (A1-A13, C1-C8 already settled and not re-raised).

## Baseline Conventions

- **Single owner per rule.** `workflows/review-fix-loop.md`'s intro: the workflow owns control rules (cap, exit conditions, split triggers, size re-check, fix-drift, re-fire filters); pr-prep Step 3 owns the step sequence and when override-log rows are written; the code-review skill owns tier definitions (`references/rubric.md`), the override-log format and verdicts (`references/override-log.md`), and `--loop-pass`. "Each rule is stated in one place; the others link to it."
- **Override-log row contract** (`skills/code-review/references/override-log.md`, § Capture format): `Finding` must "include `path:line` and the surfacing critic so future runs can match by location"; `Original verdict` is a tier, or "for an `Accepted-immutable` row only — `Fact-check Incorrect`". Consumers: SKILL.md Step 3.5 (location match, "line is within ±20 lines of a changed hunk"), review-fix-loop.md § Re-flagged settled decisions ("same file, same line ±5"), pr-prep 3b's capture paragraph ("Finding (with `path:line` and the surfacing critic)"). Existing rows on main follow it (e.g. the 2026-11-26 `fix/board-review-fix-loop` rows cite `scripts/lib/board-answer-file.sh:114`, `scripts/lib/board-collect.sh:217`).
- **Rubric row format** (`references/rubric.md`, the template): 🔴 rows carry a `Location` column, `path/to/file:42`.
- **Tier exceptions in the Unified Severity Mapping** are bold-lead paragraphs, each scoping one class: "Unverifiable is an evidence state…", "Fact-check red is scoped by subject…", "Immutable-history exception:" (no tier, Accepted-immutable row). The Escalation Rule (§ Escalation Rule) lifts a tier on Incorrect corroboration.
- **Cap gate trigger** (review-fix-loop.md § Exit conditions and § Iteration 4): "If neither condition holds at the end of iteration 3, you have hit the cap"; the gate opens "When iteration 3 ends without an exit condition met."
- **Bold-lead paragraph names, `##` section names, kebab-case bats file names** in `test/skills/`.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `## Fix discipline` (`#fix-discipline`) | workflow section / anchor | `## Fix-commit drift check (lite)`, `## Divergence detection (stuck-loop signal)`, `## Anti-patterns` | `workflows/review-fix-loop.md` H2s | Consistent — noun-phrase H2; added to the intro's owned-rule list |
| "**Findings about the loop's own records are 🟢.**" | rubric exception paragraph | "**Fact-check red is scoped by subject (decision 031).**", "**Unverifiable is an evidence state, not a severity.**", "**Immutable-history exception:**" | `skills/code-review/references/rubric.md` § Unified Severity Mapping | Consistent in form; its precedence against its neighbours is unstated (Finding 3) |
| "the loop's own records" (term) | vocabulary | "loop-written lines and records" (research), "review artifacts" | `docs/working/research-2026-12-01-review-loop-cap-research.md`; `workflows/review-fix-loop.md` | Consistent; defined twice, in two owners (Finding 4) |
| "per-branch, not per-session" | cap vocabulary | "per-loop, not per-session" (replaced), "each has its own iteration counter" | `workflows/review-fix-loop.md` (main); `workflows/parallel-worktrees.md` | Consistent — same shape as the phrase it replaces; parallel-worktrees' per-item counters are per item branch, so still agree |
| "**The counter carries across dispatches on one branch.**" | bold-lead rule | "**A superseding loop closes the old one.**" | `workflows/review-fix-loop.md` § Hard cap | Consistent |
| "cap decision" (link text → `#iteration-4-cap-exceeded-decision-gate`) | term / anchor | "written decision", "cap-exceeded decision gate" | `workflows/review-fix-loop.md` § Iteration 4 | Consistent — anchor resolves (fact-check) |
| `#exit-conditions-iterations-13` (new inbound links from SKILL.md Stage 1, mechanic 4) | anchor | `#qualifying-author-note`, `#step-1-determine-scope` | `skills/code-review/SKILL.md`, `workflows/pr-prep.md` | Consistent — resolves; pinned by `review-fix-discipline.bats` case 5 |
| `test/skills/review-fix-discipline.bats` | test file | `code-review-factcheck-replication.bats`, `code-review-format-contract.bats` | `test/skills/*.bats` | Consistent — kebab-case, `# @category fast` header, `setup()`/`fail()` helpers as siblings |

## Findings

#### 1. The fix discipline's "not line number" rule names override-log rows, whose owning format requires `path:line` for matching

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md`, § Fix discipline, third bullet
**Move:** 3 (consumer contract), 4 (consistency across owners)
**Confidence:** High
**Legibility-target:** for-author

Precedent: `Finding` cell carries `path:line` in `skills/code-review/references/override-log.md` (§ Capture format) and the rows of `docs/reviews/override-log.md`

Evidence: the new bullet says each fix "cites code in a record (rubric, research doc, override-log row, commit message) by path and name, not line number". The override-log format, owned by the code-review skill, says the `Finding` cell must "include `path:line` and the surfacing critic so future runs can match by location, category, and source", and pr-prep 3b's capture paragraph repeats "Finding (with `path:line` and the surfacing critic)". Two consumers key on that line: SKILL.md Step 3.5 ("The `Finding` cell records a `path/to/file:line` location … within ±20 lines of a changed hunk") and the workflow's own Re-flagged filter ("same file, same line ±5"). The rubric template's 🔴 `Location` column is `path/to/file:42` too. The branch's own override-log row already follows the new rule and drops the line ("`test/skills/review-fix-discipline.bats` 'pins all of the above'"), so it can only match by category or wording. The rubric's new record tier also calls "a stale line number" 🟢 while keeping the tier of "a line a script or a later pass parses", and the override-log `path:line` is that kind of line. An agent following both owners gets opposite instructions for the same cell.

**Recommendation:** Delete the parenthetical from the bullet, so "a record" means the rubric's definition (this also settles Finding 4), and keep the line-number rule for prose: e.g. "cites code in a record's prose by path and name, not line number". Net change is about zero lines.

#### 2. "Already past the cap" misses the branch the rule was written for, and says nothing of a cap decision already recorded

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md`, § Hard cap, the counter-carry paragraph, last sentence
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author (the build-loop consequence: for-owner)

Evidence: "A loop that finds its branch already past the cap writes the [cap decision](#iteration-4-cap-exceeded-decision-gate) before any further pass." The evidence case (cap research, the every-pass unit) is a branch whose first dispatch "ended its loop at iteration 3 by exit condition 1", then took a pass after a merge of main. That branch is *at* the cap, not past it. The gate's own trigger, "When iteration 3 ends without an exit condition met", does not fire either, because an exit condition was met. So the case the paragraph exists for falls between the two sentences. Only the reading "the next pass would be iteration 4" makes the rule fire, and the text never states it. In the other direction, the sentence takes no account of a decision already on record. An `escalate` grant ("a new `Iteration 4 of N` header must reflect the revised bound") and a `split` that "repurposed [the PR] as the integration branch" both leave a branch past 3 that already has its decision, and a literal reading makes such a loop write a second one. (Stage 1 escalated this half.) Consumer note: `scripts/build-loop.sh`'s loop prompt tells a sent-back loop to "re-run pr-prep's review-fix loop" after merging the default branch. Under the carry rule, a branch that used three iterations now reaches the gate on every such send-back. In an autonomous loop the gate defaults to `split`, or to `escalate`, which files a question for the owner. That is the brief's intent (criterion 4), but it is a new owner stop on the auto send-back path, and `scripts/build-loop.sh` is outside this branch's scope.

**Recommendation:** Reword in place: "A loop whose branch has used the cap's iterations (or a granted bound's) and has no cap decision recorded for the next one writes the cap decision before any further pass." Name the auto send-back consequence in the merge entry so the owner sees it.

#### 3. The record tier states no precedence against the immutable-history exception or the Escalation Rule, and the branch's own A7 shows the gap

**Severity:** Inconsistent
**Location:** `skills/code-review/references/rubric.md`, § Unified Severity Mapping, "Findings about the loop's own records are 🟢." and the "Immutable-history exception"; `docs/reviews/override-log.md`, the 2026-12-01 `feat/review-fix-discipline` row; branch rubric rows A7, C5
**Move:** 4 (consistency), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

Evidence: the new paragraph tiers record findings, commit messages included, as "🟢 Consider, whatever its mapped tier". The paragraph above says a fact-check Incorrect about "an *already-merged commit message* (or any artifact no new commit can edit) is not a tier at all". The Escalation Rule lifts a tier on "a fact-check verdict of **Incorrect**". None of the three says which applies first to a claim in a commit message. The branch shows the result. A7 and C5 are both Mostly-accurate findings about this branch's unmerged commit messages, yet A7 sits in 🟡 with Status `Accepted-immutable` and C5 sits in 🟢 Open. A7's override-log row writes `Fact-check Incorrect` as its Original verdict, and its own Reason cell says "(the verdict was Mostly accurate)". That breaks the format's contract (`Fact-check Incorrect` is allowed "for an `Accepted-immutable` row only", and the exception covers Incorrect only). A7 also keeps the 🟡 rubric-row form, which the format reserves for "where the log cannot be edited". Step 3.5 and the Re-flagged filter treat `Accepted-immutable` rows as settled `Won't-Fix`, so the misstated verdict is a line a later pass parses. By the branch's own record tier, that keeps its mapped tier rather than dropping to 🟢. (Stage 1: Incorrect, and an escalation.)

**Recommendation:** Add one clause to the record-tier paragraph, e.g. "; it applies before the immutable-history exception, which keeps a fact-check Incorrect a reader acts on". Then re-tier A7 as 🟢 like C5, and either remove the override-log row or rewrite it as an ordinary 🟢 `Won't-Fix` row. Removing it fits the fix discipline better.

#### 4. "The loop's own records" is listed in two owners, the drift pass 1 already caught

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md`, § Fix discipline, third bullet's parenthetical; `skills/code-review/references/rubric.md`, record-tier paragraph's parenthetical
**Move:** 2 (naming against the grain: one term, one definition)
**Confidence:** High
**Legibility-target:** for-author

Precedent: each rule stated once and linked from elsewhere, per the ownership intro in `workflows/review-fix-loop.md`

Evidence: the workflow lists "(rubric, research doc, override-log row, commit message)" and the rubric lists "(its rubric file, research doc, override-log rows or commit messages)". Pass 1's A4 was these two lists disagreeing, and its fix synced them rather than leaving one source. That is the narrowing the new section's second bullet ("restates no rule in a comment or record, and points to the rule's one source instead") rules out. The rubric owns tier definitions, so the rubric's list is the source.

**Recommendation:** The edit in Finding 1 (delete the workflow's parenthetical) removes the copy. Nothing else is needed.

#### 5. SKILL.md Step 1 still says "Every earlier pass in the loop takes the delta range", against the full-scope fallbacks just above it

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md`, Step 1, "Loop-pass default range" paragraph
**Move:** 4 (internal consistency of a contract the branch edited)
**Confidence:** High
**Legibility-target:** for-author

Evidence: the same paragraph sends a pass with no rubric file, a missing or non-ancestor stamp, or a `Loop closed at` line to "full-branch scope". The first pass of every loop is one of those (the branch rubric says "Full scope (no earlier rubric for this branch)"). The branch edited this sentence to drop "including the first of 2-clean's two clean passes" and kept the overclaim. The sentence's only job is to restate the rule above it, wrongly. (Stage 1: Mostly accurate, pre-existing.)

**Recommendation:** Delete the sentence. The rule above it already gives every case.

#### 6. Step 1 says the cost "weakens" decision 031's resampling argument; Stage 1 now says its proviso is unmet

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md`, Step 1 "Cost to recall" sentence; Stage 1 "Replication is loop-aware" paragraph
**Move:** 4
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: Step 1: "which weakens decision 031's N≥3 resampling argument for k=1 on that code". Stage 1 (this branch): "provided more than one clean pass is required, which the exit rule does not". One file gives two different statuses for the same argument. (Stage 1: Mostly accurate.)

**Recommendation:** Cut "which weakens decision 031's N≥3 resampling argument for k=1 on that code;" so the sentence reads "…redrawn only on each loop's first and final passes; the mitigation is…". Stage 1 stays the one place the argument's status is stated.

#### 7. The fix discipline's re-fire bullet repeats the divergence-detection action in the same file

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md`, § Fix discipline, fourth bullet; § Divergence detection, Action step 2; `workflows/pr-prep.md` 3b first sentence
**Move:** 4
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: "treats a finding that re-fires after a fix as a sign to remove the restatement or rethink the approach, not to narrow the fix ([divergence detection]…)" against Action 2's "Do not patch the re-fired finding again at the same surface". pr-prep 3b already routes re-fires there. The bullet links its source and adds one new idea, "remove the restatement". The brief requires the rule (criterion 2) and case 1 of the bats pin checks its phrase, so this is a note only.

**Recommendation:** No change needed now. If the section is edited again, the bullet could carry only the new part ("…first ask whether a restatement can be removed") and leave the rest to the link.

## What Looks Good

- **One exit rule is in place.** Stage 1 and short-circuit mechanic 4 now link `review-fix-loop.md#exit-conditions-iterations-13`. Mechanic 5 says "the merge decision", and Important Reminders drops the 2-clean pairing. `rg` over `workflows/ skills/ guides/ global-instructions/ scripts/ hooks/` finds no `0R+0A`, "2-clean" or clean-pass count. The pin bans both spellings and checks that the target heading still exists. That is the right contract test: it fails on a restatement and on a broken link.
- **The ownership intro was updated** to list "the fix discipline" with the workflow's other rules, and pr-prep 3b links to it rather than restating it.
- **The counter vocabulary is consistent across the file**: "per-branch", "this branch's counter" in both split paths, and "another branch, a split's included, starts at zero" agreeing with the split option's "fresh counter". `parallel-worktrees.md`'s "each has its own iteration counter" still holds, because each item has its own branch.
- **pr-prep 3a's pointer is now a resolving link** (`SKILL.md#step-1-determine-scope`), and mechanic 6 names the `Fact-check runs:` line with a link to its format owner. Neither restates the format.
- **The replication bats edit** swaps a pinned restatement (`2 consecutive clean passes`) for a pinned link. It follows the convention the branch sets.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "Not line number" rule names override-log rows, whose format and matchers need `path:line` | Inconsistent | `workflows/review-fix-loop.md` § Fix discipline, bullet 3 | High |
| 2 | "Already past the cap" misses the at-cap re-dispatch it was written for, and ignores a recorded decision | Inconsistent | `workflows/review-fix-loop.md` § Hard cap, counter-carry paragraph | Medium |
| 3 | Record tier has no precedence against the immutable-history exception or Escalation Rule; A7's override row writes a false `Fact-check Incorrect` | Inconsistent | `skills/code-review/references/rubric.md` § Unified Severity Mapping; `docs/reviews/override-log.md` last row | High |
| 4 | "The loop's own records" defined in two owners | Minor | `workflows/review-fix-loop.md` § Fix discipline; `rubric.md` record-tier paragraph | High |
| 5 | "Every earlier pass … takes the delta range" contradicts the full-scope fallbacks | Minor | `skills/code-review/SKILL.md` Step 1 | High |
| 6 | Step 1 "weakens" vs Stage 1 "proviso unmet" | Informational | `skills/code-review/SKILL.md` Step 1, Stage 1 | Medium |
| 7 | Re-fire bullet repeats divergence detection's action | Informational | `workflows/review-fix-loop.md` § Fix discipline, bullet 4 | Medium |

## Overall Assessment

The branch meets its central contract goal. The skill no longer states an exit rule, the links resolve, and a pin holds both in place. The new names follow the files' conventions. Three contract seams remain, each fixable in place with roughly zero net lines.

1. The line-number rule collides with the override-log format that the matchers read (Finding 1). Deleting a parenthetical fixes it and also removes the duplicate record list (Finding 4).
2. The carry rule's trigger misses the at-cap case it was written for (Finding 2). Rewording one sentence fixes it.
3. The record tier has no stated precedence against the immutable-history exception (Finding 3). Its first use on this branch already wrote an off-contract override-log row, and the row's Original verdict is a line Step 3.5 and the Re-flagged filter read.

Findings 5 and 6 are leftover restatements in SKILL.md Step 1. Deleting them is the fix the branch's own discipline calls for. Before the fixes, an agent following the documents as written could write misleading override rows and would hit an ambiguous cap gate after a merge of main.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/api-consistency-review-2026-12-01-review-fix-discipline-final.md in the worktree, structured per the api-consistency-reviewer skill."
- **Answered:** Saved at that path, with every section the skill requires (Baseline, Name-Pattern Audit, Findings, What Looks Good, Summary Table, Overall Assessment). Every finding has Severity, Location, verbatim Evidence, Confidence and Legibility-target. Every recommendation removes or rewords text rather than adding rules.
- **Out of scope:** `scripts/build-loop.sh` (the auto send-back consequence is noted, not reviewed); `docs/decisions/` (decision 031's 2-clean reconciliation is the owner's, per the research doc); A1-A13 and C1-C8 (settled, not re-raised; Finding 3 builds on A7/A8 because their fix left a new contract break).
- **Escalate:** (a) Finding 2's consequence: every auto send-back of a branch that used three iterations now reaches the cap gate, and in an autonomous loop the gate can file an owner question. The owner should see this in the merge entry. (b) Finding 3's precedence (record tier before or after the immutable-history exception) is a rule choice. The recommended order, record tier first, makes A7 and C5 agree.
