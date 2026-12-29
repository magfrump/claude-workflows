Commit: c1cc01a3

# Tech debt triage: the unread commits of four merges

Five items: two worth fixing now (both small), two to fix when someone is next in the file, one to watch. A sixth candidate, `loop-spend.py`'s hand-kept lists, was measured and needs nothing (see the end).

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | A critic-gating exception is stated only in a section its readers have ruled out | Medium | +0 (inert) | | Minutes | None | Fix now |
| 2 | A hand-kept list of which steps may read old records; already stale | Medium | +1 list edit per step that starts reading records | | Minutes | None | Fix now |
| 3 | One test pins 43 phrases of the go rule, on lines of up to 1,220 characters | Medium | about +4 pins per wording commit so far | | About an hour | None | Fix opportunistically |
| 4 | The text-only pass rules are restated in six files | Medium | +1 round of copy edits per rule change | | Hours | Next change to pass counts | Fix opportunistically |
| 5 | The dev-cycle skill grows faster than its split plan assumed | Medium | about +3,300 characters per day (last 7 days) | | Days | Watch Q-530 (does the read-back rule work) | Defer and monitor |

---

## 1. The "fails only condition 2" exception is not where the critic decision is made

**Location:** `skills/code-review/SKILL.md:164-165`; missing from Stage 1.5, `:856-915`
**Nature:** rule placement
**Severity:** Medium · **Confidence:** high on the text, medium on how often it bites · **Legibility-target:** for-author
**Cost of Deferral:** `+0 — inert`

**Evidence** (`:164-165`): "a doubt about either means the full review (one that fails" / "only condition 2 still gets the security and API-consistency critics, whatever Stage 1.5 says):"

### Carrying Cost: Medium
- Commit 44a9233c put this rule in a parenthesis inside the definition of text-only. It applies only to branches that are *not* text-only, whose reviewer has just been sent to the full review.
- Stage 1.5 decides which critics run and never mentions the rule. Its table says to skip the security critic when a "Diff is copy-only", which can fit a Markdown-only branch that failed condition 2.
- The other text-only exceptions I checked (Stage 1, first-red, Stage 2.5) are repeated where they apply. This one is not, and no test pins it.

### Fix Cost
- **Scope:** localized. **Effort:** minutes. **Risk:** low; a repeated sentence is one more copy (item 4), so move it.
- **Incremental?** Yes.

### Urgency Triggers
- None identified.

### Recommendation
**Recommendation:** Fix now

Move the parenthesis to the start of Stage 1.5: "A branch whose files pass the [text-only scope](#text-only-scope)'s command but which fails its condition 2 keeps the security and API-consistency critics: skip neither here." Add one pin on Stage 1.5's text.

---

## 2. The list of steps that may read old records is kept by hand

**Location:** `skills/dev-cycle/SKILL.md:1486`, pinned in part at `test/scripts/build-loop-orchestrator.bats:890`
**Nature:** hand-kept list
**Severity:** Low · **Confidence:** high · **Legibility-target:** for-author
**Cost of Deferral:** `+1 list edit per step that starts reading records`

**Evidence** (`:1486`): "them only for what steps 0.1 (the last pass and any later result), 0.5, 1, 2, 4, 4b and 7 take from the"

### Carrying Cost: Medium
- The fact-check found the staleness (Claim 19): f51b6ddb made step 8 read finished loops' `spent:` lines, and the list does not name step 8.
- The cause is the list itself, since each reading step already says what it reads. Its opening line has been edited in 8 commits.
- If followed literally, the cycle would skip the lookup, and the Size line would say no loop is logged yet.

### Fix Cost
- **Scope:** one sentence and one pin. **Effort:** minutes. **Risk:** low; keep the later clause on which lines come from the last full block, and keep the limit on reading whole files.
- **Incremental?** Yes.

### Urgency Triggers
- The first go question written after a build loop has logged its spend.

### Recommendation
**Recommendation:** Fix now

Replace the step numbers with "reading them only where a step says to, and only for what it names". Adding "8" also works, but leaves the list to go stale again.

---

## 3. One test pins 43 phrases of the go rule

**Location:** `test/scripts/build-loop-orchestrator.bats:1902-1930`, longest line `:1914`; same pattern at `test/skills/code-review-factcheck-replication.bats:312-365`
**Nature:** tests that pin sentences
**Severity:** Low · **Confidence:** high · **Legibility-target:** for-author
**Cost of Deferral:** about `+4 pins per wording commit` over these merges

**Evidence** (`:1914`, excerpt ending inside its line): "`"${q}keep$q is the go, item ${q}Q-NNN=go$q" "read every iteration until its brief closes`"

### Carrying Cost: Medium
Pins in this test's three phrase loops, before and after each commit:

| Commit | Removed | Added | Total after |
|---|---:|---:|---:|
| 8cdfeb62 | 4 | 7 | 29 |
| 5ab545de (already reviewed) | 6 | 13 | 36 |
| 8156dc78 | 5 | 6 | 37 |
| f51b6ddb | 1 | 4 | 40 |
| 428b7668 (already reviewed) | 3 | 5 | 42 |
| d8219e35 | 1 | 2 | 43 |

- 56f8fd72 exists only to repair two pins. Its message says "the full health check caught both; the wording change was deliberate."
- With several pins on one long line, any edit replaces the whole line. The diff hides which phrase changed, and parallel branches will conflict there.
- The pins do have value: they stop a rule from being deleted unnoticed. The executable half of the test (`:1931` on) is the stronger part.

### Fix Cost
- **Scope:** one test. **Effort:** about an hour. **Risk:** low; dropping a pin removes its guard against deletion.
- **Incremental?** Yes.

### Urgency Triggers
- Two branches editing the go rule at once.

### Recommendation
**Recommendation:** Fix opportunistically

At the next edit of this test, put one phrase on each line. Keep pins for what starts, stops or merges a loop, and shorten them to the deciding words. Drop explanatory ones such as "it compares loops and is not a bill". A separate unit is not worth its review cost.

---

## 4. The text-only pass rules are restated in six files

**Location:** the owning texts are `skills/code-review/SKILL.md:161-208` (scope and critics) and `workflows/review-fix-loop.md:77-89` (pass count). Restated at:
- `skills/code-review/SKILL.md:20`, `:149`, `:318`, `:333`, `:531`, `:771`, `:1430`
- `skills/code-review/references/rubric.md:35`, `:37`
- `workflows/pr-prep.md:159`, `:235`, `:255`
- `guides/pr-prep-quick-ref.md:23`, `:53`
- `scripts/build-loop.sh:2485`

**Nature:** duplicated rules
**Severity:** Low · **Confidence:** high · **Legibility-target:** for-author
**Cost of Deferral:** `+1 round of copy edits per change to the rule`

**Evidence** (`skills/code-review/SKILL.md:1430`): "final confirming pass (decision log 63); k=1 on a text-only scope (decision log 100) — byte-identical"

### Carrying Cost: Medium
- The copies have already drifted once each way: ea65edaf and a34ad03a are commits that only align wording the drift check flagged. 44a9233c then had to correct "none with `--loop-pass`" in two places in `pr-prep.md`.
- I found no contradiction among the copies now.
- Several copies have no test, including `SKILL.md:20`, `:149`, `:333`, `:1430` and `rubric.md:35`.

### Fix Cost
- **Scope:** cross-cutting. **Effort:** hours. **Risk:** medium; some copies sit where an agent acts, and removing those would recreate item 1.
- **Incremental?** Yes.

### Urgency Triggers
- The next change to pass counts or fact-check run counts. The rule rests on a replay of five branches, so a revision is likely.

### Recommendation
**Recommendation:** Fix opportunistically

At that change, remove the copies that decide nothing (`SKILL.md:20`, `:1430`, and the count in `:333`) and link to Stage 1. Keep the ones at a decision point, and keep the build-loop prompt's.

---

## 5. The dev-cycle skill is outgrowing its split plan

**Location:** `skills/dev-cycle/SKILL.md` (1,725 lines); new text at `:886-900`, `:1182-1204`, `:1292-1319`. The plan is `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:136`.
**Nature:** structural growth
**Severity:** Medium · **Confidence:** high on sizes, medium on consequences · **Legibility-target:** for-orchestrator-synthesis
**Cost of Deferral:** about `+3,300 characters per day` over the last 7 days; one week's rate, not a forecast

**Evidence** (plan `:136`, excerpt): "The file is growing. It held 89,727 characters on 2026-11-24"

### Carrying Cost: Medium
- The skill was 124,852 characters at the end of 2026-12-22 and is 148,204 now. The plan assumed about 1,240 a day.
- These four merges span 7,975 characters of that growth. The unread commits account for only 1,933, so they are a small part of the problem.
- After a conversation summary, only the first 60,000 characters come back. All the go-rule text starts later (step 7's rule at about 99,900, step 8's at 109,600, step 10's check at 137,100). After a summary, "do not start without a go" therefore depends on the read-back rule.
- Watch Q-530 tests that rule and has counted 0 of the 6 summaries it needs.

### Fix Cost
- **Scope:** systemic. **Effort:** days. The plan's second unit moves 13,669 characters, now about 4 days of growth rather than the 11 it was credited with. **Risk:** medium; a moved block can go unread.
- **Incremental?** Yes.

### Urgency Triggers
- Q-530 reading "wrong", or its script still printing "cannot tell" at the next full cycle that follows a summary.
- Claude Code changing the 60,000 cut. It has moved once already.

### Recommendation
**Recommendation:** Defer and monitor

Do not start a split now: the design makes its second unit wait for Q-530. When Q-530 closes, redo the payback sum with the current size and rate before building. The go rule is a poor candidate to move out, because it is read every iteration.

---

### Recommended Order
Do items 1 and 2 together as one small text change with its pins. Item 3's one-phrase-per-line change can ride with item 2, which edits the same test file. Item 4 waits for the next change to the review rules, item 5 for Q-530.

## Checked and not listed

**`scripts/loop-spend.py:43-49`, the known usage fields and row types.** Verdict: Carry intentionally. **Legibility-target:** for-orchestrator-synthesis. **Confidence:** high.
- **Evidence** (`:47`): "# Row types that hold no request's usage of their own (a tool result in a `user` row can"
- I ran the installed script, identical to main's, on 318 top-level agents logged by Claude Code 2.1.333 to 2.1.358. 306 gave a total. All 12 `?` results were "2 logs for agent", the case already acknowledged. None came from an unknown field or row type.
- The lists have needed no upkeep across those versions, and a new shape they catch shows as `?` in the record. The fact-check's Claim 7b (shapes they miss) is separate.
- **Revisit when** a `?` first names an unknown count or row.

## Goal-Alignment Note

- **Success criterion:** "a short report in the tech-debt-triage format, returned as your final message: at most five items, each with file and line, the carry cost, the fix cost and a verdict."
- **Answered:** all four kinds of debt you named: rules in several files (1, 4), hand-kept lists (2, and `loop-spend.py`), skill growth (5), pinned sentences (3).
- **Out of scope:** how a [2] or [3] reaches a merge or later run, the per-run `spent:` lines, the settled points, and whether the changes should have been made.
- **Escalate:** item 1. It affects which critics run on a Markdown-only branch that fails condition 2, so the synthesis may rate it as a review-rule gap rather than debt.
- **Decisions I made:**
  - Item 2 starts from a fact-check verdict. I kept it because the remedy differs: remove the list, not extend it.
  - Items 3 and 5 count reviewed commits from the same merges, because the cost builds up across them.
  - I ran no test suites and changed nothing in the repository. My probe script is deleted and no process is running.
