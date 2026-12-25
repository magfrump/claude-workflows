Commit: 4c6fcff7

# Tech Debt Triage: slimmed global instructions

`git rev-parse HEAD` matches. Advisory only. I ran no test suites. Sizes, skill sets and entry counts come from read-only git and Python commands.

**Overall:** the change pays down more debt than it adds. Always-loaded text falls from 39,237 to 12,577 bytes. The section that grew fastest moves to a guide read on demand. Three small fixes belong in this branch: a size ceiling, a health-check warning that will now print on every run, and three stale pointers. One item is worth filing: nothing can currently show whether sessions open the new guides.

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Fix cost | Urgency | Recommendation |
|---|---|:---:|---|:---:|---|---|
| D1 | Nothing stops the file growing back | Low today | about +1.1 KB per week at the Sept-Nov rate; near 0 since | Under an hour | Next few rule additions | Fix now |
| D2 | Health check now warns on every run | Medium | +2 standing skill warnings per run | Under an hour | First health check after merge | Fix now |
| D3 | Three pointers name the old home of the question rules | Low | +0 (inert) | Minutes | Next edit to the "Running questions" stub | Fix now |
| D4 | Question rules depend on opening a guide, and nothing records whether it was opened | Medium | +1 unchecked entry per question filed | Hours | Two-week watch window after release | Fix opportunistically (file) |
| D5 | AGENTS.md and GEMINI.md keep the old, longer wording | Low | +1 differing rule per meaning change | Hours | Another agent used regularly | Carry intentionally (accept) |

---

## D1: Nothing stops the file growing back

**Location:** `global-instructions/CLAUDE.md`; `test/agents-gemini-sync.bats`; `docs/constraints.md:16` (S2)
**Nature:** missing guard
**Cost of Deferral:** `+1.1 KB per week` at the September-November rate. Growth has been about zero since 2026-11-06, so this is a risk, not a trend.
**Legibility-target:** for-author

### Carrying Cost: Low
- The file grew from 30,343 bytes (2026-09-11) to 39,240 (2026-11-06) over about 30 commits, most adding under 1 KB.
- About two thirds of that growth (5,936 of 8,897 bytes) was the "Running questions document" section. It now lives in a guide, which removes the main growth source.
- Constraint S2 limits one change to "about 30 lines" of always-loaded context. It sets no total, so a series of small additions passes.
- The existing test on this file blocks `@` imports only. `docs/decisions/log.md` row 98 states the new size but no ceiling.

### Fix Cost
- **Scope:** localized, one test beside the import check.
- **Effort:** under an hour.
- **Risk:** low. A tight limit would block legitimate edits.
- **Incremental?** Yes.

### Urgency Triggers
- The next few rules added after an incident.

### Recommendation
**Recommendation:** Fix now

Add a test that fails above 15,000 bytes. That is the roadmap's own target (`docs/roadmap.md:132`, "Target under 15 KB") and leaves about 2.4 KB of room. The failure message should say to move detail to a guide, or raise the number with a reason. This pins size, not wording, so ordinary edits stay cheap.

---

## D2: The health check now warns on every run

**Location:** `scripts/health-check.sh:1227-1252` (`check_md_semantic_divergence`)
**Nature:** a check whose premise this change invalidates
**Cost of Deferral:** `+2 standing skill warnings per health-check run`, plus the closing "may drift silently" line
**Legibility-target:** for-author

### Carrying Cost: Medium
- The check compares the skills named in the global file with those in AGENTS.md and GEMINI.md.
- On `main` the sets match, so it reports no divergence.
- At HEAD, 13 skills are named only in the sibling files: `ai-personas-critique`, `code-fact-check`, `cowen-critique`, `dependency-upgrade`, `design-space-situating`, `draft-review`, `fact-check`, `matrix-analysis`, `self-eval`, `tech-debt-triage`, `test-strategy`, `what-if-analysis`, `yglesias-critique`.
- I reproduced this by applying the check's matching rule to both versions. I did not run the script itself.
- The warnings do not fail the check. But the dev-cycle skill says "A warning printed on every run… is a bug, not noise to live with: fix it or file it as agent work" (`skills/dev-cycle/SKILL.md:545`). Merging as is creates a work item for the next cycle, and a real mismatch would be hidden among the 13.

### Fix Cost
- **Scope:** localized, one script and possibly its test (`test/scripts/health-check.bats`, near line 861).
- **Effort:** under an hour.
- **Risk:** low. Keep the opposite direction (named in the global file, missing from a sibling), which still finds real drift.
- **Incremental?** Yes.

### Urgency Triggers
- The first health check after merge.

### Recommendation
**Recommendation:** Fix now

Remove the "in the sibling but not in the global file" skill comparison, with a comment that the global file now omits skills on purpose. Prefer that to an allowlist of 13 names, which would need upkeep. Do not put the skill names back in the global file to quiet it.

---

## D3: Three pointers name the old home of the question rules

**Location:** `skills/dev-cycle/SKILL.md:124` and `:608`; `skills/code-review/references/chat-synthesis.md:79-80`
**Nature:** stale references (fact-check Claims 29 and 30)
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-author

### Carrying Cost: Low
- Line 124 still works in two hops, through the stub in the global file.
- Line 608 cites a rule that is no longer there. It restates the rule inline, so behaviour holds.
- The dev-cycle skill files most question entries, so it is the reader that most needs the direct path.

### Fix Cost
- **Scope:** three one-line edits.
- **Effort:** minutes.
- **Risk:** low. `skills/dev-cycle/` matches `GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1065`), so a later separate fix could not self-merge and would need its own owner approval.
- **Incremental?** Yes.

### Urgency Triggers
- Someone renames or shortens the "Running questions document" stub.

### Recommendation
**Recommendation:** Fix now

The owner is already reviewing this branch, so fixing it here avoids a second approval for three lines. Point all three at `guides/owner-questions.md`. Leave the "Gloss every reference" pointers alone; that rule stayed in the global file.

---

## D4: Question rules depend on opening a guide, and nothing records whether it was opened

**Location:** `global-instructions/CLAUDE.md:115`; `guides/owner-questions.md`; `hooks/log-usage.sh:58-73`; `scripts/questions.sh`
**Nature:** a rule moved from always present to read on demand, with no measurement
**Cost of Deferral:** `+1 unchecked entry per question filed`
**Legibility-target:** for-orchestrator-synthesis

### Carrying Cost: Medium
- The pointer is well written: bold, with a clear trigger ("Before you write, answer or close an entry").
- If a session skips it, little catches the miss. The fact-check showed that an entry with no options table passes `questions.sh check`.
- The usage hook logs reads under `skills/`, `workflows/` and `commands/`, but not `guides/`. "Rules nobody opens" is the main way this change could fail, and the usage log cannot show it.
- Row 98's revisit condition includes "if question entries arrive without their options table". The dev cycle prints that trigger, but someone must inspect entries by hand to know it fired.
- The baseline is good. Of 401 archived `you: judgment` entries, 14 have no numbered options table by a simple pattern match, some of them early or machine-filed. A rise would be visible if counted.

### Fix Cost
- **Scope:** one or two scripts and their tests.
- **Effort:** hours.
- **Risk:** low to medium. `questions.sh` is gate code. A new check should warn, not fail, and only on open entries.
- **Incremental?** Yes, in this order of value:
  1. `questions.sh check` warns when an open `you: judgment` entry has no options table.
  2. `questions.sh next-id` prints the guide's path to stderr. Writers are told to run it for each new ID, so the pointer arrives when needed (constraint S4).
  3. `log-usage.sh` records reads under `guides/`.

### Urgency Triggers
- The rule map's two-week watch period, which starts at the release that installs this file.
- The first owner question that arrives without a table.

### Recommendation
**Recommendation:** Fix opportunistically

File it as one roadmap item, ideally landed before or with that release so the watch period has data. It should not hold this branch: a revert is cheap, and D3 gives the main writer a direct path. The other moved text (workflow composition, plugin list) needs no such guard, because skill descriptions still load in every session.

---

## D5: AGENTS.md and GEMINI.md keep the old, longer wording

**Location:** `AGENTS.md`, `GEMINI.md` (about 9 KB each)
**Nature:** duplicated rules, now worded differently
**Cost of Deferral:** `+1 differing rule per meaning change`. Pure rewording costs nothing.
**Legibility-target:** for-author

### Carrying Cost: Low
- Context Packing, commit triggers, skill routing and Shared Thoughts were near-copies. The siblings now hold the long form and the global file the short one.
- Some differences are in meaning. The siblings say to check whether a full `code-review` fits better, and the global file no longer does (fact-check U2). They also tie `code-review` to a PR, where the global file adds a branch about to merge.
- Claude Code does not normally load either file here, so no session sees conflicting rules. A test keeps the two siblings identical to each other.

### Fix Cost
- **Scope:** two files.
- **Effort:** hours, mostly deciding what other agents need.
- **Risk:** low. Shortening them would weaken guidance for agents without skill descriptions or hooks.
- **Incremental?** Yes.

### Urgency Triggers
- Another agent (Copilot, Cursor, Gemini) comes into regular use on the owner's repos.

### Recommendation
**Recommendation:** Carry intentionally

The longer text suits agents that lack the skill layer. One sentence in row 98 saying the siblings were left long on purpose would stop a later session from "fixing" it.

---

## Checked, no action needed

- **Tests that pin wording:** only one pins prose in this file, `test/questions-doc.bats:1058`, on the "Gloss every reference" bullet name. That is cheap and justified, because three pointers use the name. The health check compares H2 headings and workflow names, not sentences. I would not add tests for the other kept headings.
- **Duplication between the stub and `guides/owner-questions.md`:** three short facts appear in both (what the file holds, run `check`, a bare `[2]` is complete). They help a session that never opens the guide. Accept.

## Recommended Order

1. In this branch: D1, D2, D3. All are small, and D2 otherwise becomes work for the next cycle.
2. File D4 on the roadmap, aimed at the release that installs this file.
3. When this lands, close or update two roadmap ideas it overtakes: `docs/roadmap.md:132` (trim this file) and `:516` (the "until clean" phrases in the same file). Left open, they could be briefed again.

## Goal-Alignment Note

- **Success criterion:** each item has its cost to carry, cost to fix, when it turns urgent, and a recommendation of fix now, file, or accept, limited to items that would change what the owner or author does.
- **Answered:** all four questions. Duplicated rules: D5 and the stub note. Rules that depend on opening a guide: D3 and D4. Growing back: D1. Tests that pin wording: no problem found. D2 was not asked about directly.
- **Mapping to the requested labels:** Fix now = fix now; Fix opportunistically = file; Carry intentionally = accept.
- **Out of scope:** whether dropping the nudges and the decision-helper table was right (owner-approved), and the rule map's omissions (fact-check Claim 5).
- **Escalate:** nothing needs an owner decision. D3 adds gate-code paths to this branch, so its merge entry should say so.
