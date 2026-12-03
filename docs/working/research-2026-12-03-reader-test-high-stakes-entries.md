# Research: reader-test high-stakes owner entries before they land

Brief: `docs/working/briefs/2026-12-03-reader-test-high-stakes-entries.md` (at 1f326f56)
Branch: `feat/reader-test-high-stakes-entries`
Workflow: research-plan-implement (no plan-approval gate), then pr-prep Step 0 and its review-fix loop.

## Motive

The owner said "yes" to roadmap Next item (e) in Q-376 line B10 (the archived 2026-11-25 entry that asked about 28 roadmap Ideas at once), whose line asked for it "at the cost of an extra agent run and a delay each time". Two signals: Q-278 (the returned question about the test-confinement script's weaker tool) was misread by the owner as a question about the reverted Bash sandbox, while both simulated readers of its reader test named the script (their session files in `docs/working/reader-testing/q278-2026-11-18/sessions/`; the findings' C1 row graded the owner's reading unsettled, and the owner later settled it as a misread); and Q-376 reached the owner as 26 lettered lines covering 28 Ideas in one entry, one of which (B12) they could not answer because it did not say what the thing was ("no, I don't know what that is").

The benefit is real but narrow (constraint S5, establish the motive): it helps only the few entries where a misread costs most. The status quo (no test) was the alternative; the owner chose against it.

## Findings

- `skills/reader-testing/SKILL.md` has a light tier for "one entry or message to one reader": the one or two archetypes that act on it, a fresh grader, a verifier on correctness candidates, plus the real reader. Q-278's run cost 63k, 75k and 115k subagent tokens (about 250k). The skill names no callers (no callers list; its only mentions of runs are the two worked examples), so brief criterion 7's "add this one" does not apply.
- `docs/audiences/owner.md` has four archetypes (decider, operator, returner, acting agent); Q-278's light run used the decider and the acting agent, the two that act on an entry.
- `skills/dev-cycle/SKILL.md`: entries are written at steps 0 (state and image entries), 1b (`migrate-` terminal pastes, out of scope), 2 (a fired trigger that reopens a choice), 3 (a stuck agent item, or what a met watch releases), 6 (owner calls), 7 (blocked, stopped and merge entries, `main-checkout-files`, a merged brief's host step as a terminal paste), 8 (owner calls a brief needs), and 10 (settings faults: constraints doc missing, unreadable or with no hard line, review policy unset; and `capped-STEM-N` keep-or-drop entries for a brief dispatched 4 times). All but step 10's reach main at step 9's land, which is the one point every such entry passes before the owner can see it. Step 10's entries land after it and are left untested: a settings fault asks the owner to repair a file or a setting (a constraints-doc entry can ask for a doc that holds an H line, but it reopens no existing one), and a capped entry asks keep or drop.
- `--cycle-diff` accepts a regular `.md` file under `docs/` that is not one of its protected source-of-truth files, but land step 1 stages only the cycle's own files and paths `--check-fix` printed `ok` for, and `--check-fix` skips `docs/working/` (`scripts/dev-cycle.sh` `check_fix`). So the skill names the run folder beside the cycle's own files in both staging sentences (the Rules and land step 1), keeping it to `.md` files; it is not added to the scripts' own-files set (`writable()` in the lib, gate code out of scope), and the digest's section 8, built from skip checks spread through `scripts/dev-cycle.sh`, does not check it either. (Found by review pass 2; the first draft said it landed as is. Pass 3 moved it out of the own-files list, where it gave the term two meanings.)
- The skill's step text is pinned in `test/scripts/build-loop-orchestrator.bats` through its `sect` helper and `want` checks.

### Count over the last 30 days (constraint S7, measure before budgeting a saving, read here as: measure the extra runs before calling them rare)

Source: every `### Q-NNN` entry in `docs/working/questions.md` and `docs/working/questions-archive.md` at 1f326f56 with `**Opened:**` from 2026-11-02 to 2026-12-02 (a Python split on the heading; every entry has an Opened date).

| Entries opened | Count |
|---|---|
| All | 147 |
| Merge entries (slug `merge-` or `merge-gate-`), out of scope | 89 |
| `you: terminal` pastes, out of scope | 18 |
| Eligible (`you: judgment`, `you: fyi`, `you: walkthrough`) | 40 |
| High stakes under the definition below | 7 |

The seven: Q-272 (option [1] makes an exception to H2), Q-278 (same, returned), Q-281, Q-282, Q-283 and Q-284 (the constraint-drift audit's four calls, filed in one iteration on 2026-11-13, each with an option that adds a hard line), and Q-300 (a `you: fyi` withdrawing Q-278 after the owner's misread). Candidates read and left out: Q-269 (asks whether to run an audit that might later propose changes), Q-274 (an option about briefs, not about an H line), Q-295 (cites H2 as a reason, no option changes it) and Q-323 (mentions H1's known exception; its options change merge approval, not H1). The step's grep also matches Q-325 and Q-391 ("HARD", "hard cap"), read and left out the same way.

One test run per iteration covers 4 iterations in 30 days (opened 2026-11-10, 11-11, 11-13 and 11-18), none after 11-18; one run per entry would have been 7. The busiest iteration had 4 such entries. The one measured price is a lower bound: about 250k subagent tokens for a one-entry light run with two readers and a grader and no verifier (Q-278, whose reader agent type the repo does not record; its verifier did not run). A multi-entry run costs more (more sections, releases, tasks and correctness candidates), by an amount not yet measured, so the 30-day cost is about 4 x 250k = 1M tokens, from one run whose reader type may differ (Explore readers may read more or less), and likely more for multi-entry runs. Each run's record line carries its tokens and minutes, so the first real runs supply the measured figure.

## Definition of "high stakes" (brief criterion 2)

An eligible entry (not a merge entry, not a `you: terminal` paste) is high stakes when either holds:

1. **It reopens a hard constraint:** its question or an option in its table would add, remove, reword or make an exception to an `H` line of `docs/constraints.md`. Mechanically: run `rg -n -i -w -e 'H[0-9]+' -e hard` (case-insensitive, so "Hard" matches) over the drafted entry; for each entry it matches, read the question and every option and decide; an entry with no match is not high stakes on this test.
2. **It follows a misread:** it re-asks, rewrites, withdraws or follows up an earlier entry whose owner answer showed a misread. The cycle knows from one of three signals, each quotable: the owner's own words say they did not know what it was or misread it (B12's "I don't know what that is"); the answer is about a different subject than the entry asked, the record naming both in one line; or a reader test graded the answer *misread* or *unsettled* (Q-278's C1).

Each eligible entry's record line names the tests that held (`H-line`, `misread` or `H-line+misread`), or says `not high stakes`, so an entry that should have been tested and was not shows in the record.

## Design choices

Seeded with the brief's constraints and `docs/constraints.md` (H1-H4 hard; S2, S3, S4, S7, S10 the ones that bear).

**D1. Where the step lives (3+ options; divergent design, Path A).**

| Option | H1-H4 | Soft lines | Verdict |
|---|---|---|---|
| A. Inline at every filing step (0, 2, 3, 6, 7, 8) | pass | fails S3 (one rule stated six times) | pruned on ranking |
| B. A Rules bullet that carries the whole procedure | pass | S4: prose away from the moment it runs; the Rules are read once at the top | weaker |
| C. A paragraph at step 9, before the land, plus a one-sentence pointer in the Rules' "Attention is the budget" | pass | S3 one source, S4 at the moment the entries are about to reach main; one run per iteration (S2) | **pick** |
| D. A new numbered step 8b | pass | renumbers nothing but adds a step every pass reads; same effect as C | dominated by C |

C dominates: every entry that reaches the owner from steps 0-8 passes step 9's land, so one place covers them all, and it is the only place where the whole iteration's entries are known, which makes batching possible.

**D2. How many runs (3 options; Path A).** One run per entry (7 in 30 days), one run per iteration over all its high-stakes entries (4), or a cap of N per iteration with the rest filed untested. A cap creates the "should have been tested and was not" failure by design; per-entry runs pay the fixed per-run overhead (spawns, briefs, profile documents) 7 times instead of 4 (the token saving is unmeasured). One run per iteration, the entries as the post's numbered sections, dominates.

**D3. Depth (3 options; Path A).** Readers are spawned with the `Explore` agent type, which has no Edit or Write, since an entry can quote loop text and the reader brief is filled verbatim with no evidence line (review pass 2, security finding 2). It keeps Bash, Read, web and MCP tools (it lacks Edit, Write, NotebookEdit and Agent, among others), and unlike the cycle's other subagents the readers carry no evidence line: the stated residual, which S1 (proportionate measures) accepts once stated, and which the findings header discloses. A narrower reader agent (Read, Glob, Grep only) would need an agent definition this skill does not ship in every repo it runs in; the final review pass weighed it and left it as the residual. Step 9 detects what it can after the fact on every exit, abandoned runs included: before the first spawn it records each checkout's HEAD and `git --no-optional-locks status --porcelain --ignored --branch` (so a branch switch shows, without taking the shared index lock), and the sha256 of every file either checkout lists as changed or untracked (the questions files among them), and compares them after stopping every subagent; it checks `post.md` against its sha256, keeps only regular `.md` files in the run folder whose names and sha256 the orchestrator noted when it wrote them, with static scripts that read `git ... -z` themselves, so neither the snapshot hashing nor the removal ever types a reader-chosen name into a command line (a reader's Bash write there is deleted and recorded, unless a gitignore rule matches its name, when it is never listed or staged; a missing one is recorded; final review passes 4 to 7), checks each staged blob's hash and that only noted names are staged, after staging and before `### Paths landed` and the record's last write, and reads each session file before grading, and every run-folder file before staging, for a quoted outside path or a credential-shaped string. A probe in a scratch repo confirmed that the hash list catches a second edit to an already-changed file and a new file inside an untracked folder, which the status listing alone misses. Writes inside an ignored folder git lists as one line (MAIN_WT's `.worktrees/`), content changes to ignored files, mode-only changes to a file listed with unstaged changes or as untracked, writes outside the two checkouts, changes inside `.git` other than HEAD, the branch and the index's content (index flags such as `assume-unchanged`, other refs and config among them), a write after the exit check to a file outside the run folder or a new run-folder file (never staged), reads and web or MCP calls go unchecked (final review passes 1 to 6). A tested script under `scripts/` for the snapshot and removal, rather than one each run writes from this text, is left for the dev cycle (below). A MAIN_WT change may be another session's or the owner's, so the final message says a write there may not be the readers'. The grader's and verifier's briefs carry the evidence line. The skill's light tier as written (decider and acting agent, fresh grader, verifier on candidates), one simulated reader only, or an orchestrator self-read against the profile. The self-read is what the skill calls degraded (the orchestrator wrote the entry and the key, so it is warm), and one reader loses the acting agent, which is the archetype that catches a reused option label the cycle will act on. Brief criterion 3 names the light tier; it is the pick. Five departures from the light tier are disclosed in the findings header, as the skill's "Disclose when you degrade" asks: no staged release (one group), no real reader (the owner reads it once it lands), no re-run (the owner is the next round), no fresh grader on the claim-change list, and a Part A that does not block filing (H4: an open item is glossed in the entry and named under the record's `open:`).

**D4. What happens when the run fails (one option; brief-mandated).** The test never holds an entry: it files as written, the record says the test did not run and why, and the final message names it. Rule followed: H4 (an LLM judgment is a detector, never an enforcement primitive; a new judgment check ships advisory). H2's fail-closed rule binds gates and boundaries, and its fall-through clause binds cost-saving pre-steps; this is neither, it is an added advisory check, and refusing to file on a model's reading would hold the owner's question on a judgment, which H4 forbids, and leave the owner waiting on nothing they can act on (S10).

**D5. What a revision may change (one option).** The skill's claim-preservation gate, made concrete for an entry: a revision may reword, gloss and add what a reader lacked, but never renumbers, relabels or reorders an options table's rows and never edits loop text (a blocked entry's options, quoted marker lines, `> ` lines), because the owner answers by number and, for an entry a brief or loop reads, a loop applies its own row (review pass 2, security finding 1); no row is removed or added, since for such an entry `--check-answer` reads the answer's `[N]`, bare `N` or the word, never the row's label, with fixed meanings (keep, drop, done); an option a Part A item made wrong gets a gloss instead, and each gloss above a frozen row is on the claim-change list (final pass, replacing pass 3's struck rows); it changes the question, an option's consequence, the interim or a pick only where a Part A (correctness) item made it wrong, and the record lists each such change.

## Pre-mortem (brief criterion 4)

1. **An entry that should have been tested was not.** The cycle drafts a constraint call at step 6 that says "make the fallback a stated exception" without the letter H, so the grep misses it. Mitigation: the grep also matches the word `hard`; each eligible entry's record line states its verdict, so a miss is visible in the record and to the spot-check. Residual: an entry that reopens a hard line in neither words, or spells them `H-2` or `hardline`, is missed; the misread test does not depend on the grep.
2. **A revision changes the question's meaning.** Readers ask for a simpler question; the revision drops an option's condition, and the owner answers a different question than the loop asked. Mitigation: D5's gate (option numbers and loop text frozen), the record listing each changed claim with its Part A item, and the run folder (`post.md` holds the frozen original) staged by name at the land beside the entry, so the two can be diffed. Residual: no fresh grader checks the claim-change list (there is no second round), which the findings header discloses.
3. **The extra run's cost on a day with many entries.** A constraint audit like 2026-11-13's files four such entries in one iteration. Mitigation: one run per iteration (D2), so four entries cost one run; the measured rate is 4 runs in 30 days. If a run fails part way, or is still going 45 minutes after its first spawn, checked at each task notification and at least every 540 s inside the iteration (a wakeup would start the next iteration instead; final review pass), its subagents then stopped by task ID, D4 files the entries untested and says so, with the tokens and minutes spent. A slow run still delays the land and step 10's dispatch by up to that bound, plus the orchestrator's own key and revision time, on the few iterations that run it; the record's minutes run from the key to the last revision, so they show most of the delay (not the stimulus freeze before the key). The write check runs at the run's exit, before any revision, so the orchestrator's own edits to the entries are never counted as writes.

Bypass families (the skill is gate code under GATE_CODE in `scripts/lib/dev-cycle-read.sh`): this step adds no check that a branch or loop could bypass to merge; it changes only what the orchestrator does to its own entries. A cycle that skips it is visible in the record's `### Questions filed` lines.

## Gotchas

- Entries filed at step 10 land with step 10's own land, after step 9; they are settings faults or `capped-` keep-or-drop entries, which the step text names. (Review pass 1: the text first called them all settings faults.)
- A reader-test answer of the owner's is testimony, never the entry's answer (the reader-testing skill's step 5): this step never asks the owner a task, so the case does not arise.

Failure-pattern grep: FP-157 (unrelated: a cost guard bypassed by a pinned value; the grep was `grep -inE 'reader.test|owner.entr|misread|questions\.md|skill.text|dev-cycle/SKILL|pinned|bundled' docs/failure-patterns.md`)

## Files read

- `docs/working/briefs/2026-12-03-reader-test-high-stakes-entries.md`
- `docs/roadmap.md` (Next item (e), Ideas "Reader-test high-stakes owner entries before filing")
- `skills/reader-testing/SKILL.md`
- `docs/audiences/owner.md` (archetype list)
- `docs/working/reader-testing/q278-2026-11-18/findings.md`
- `skills/dev-cycle/SKILL.md` (Rules, steps 2, 3, 7, 8, 9, 10)
- `docs/constraints.md` (as quoted in the dispatch)
- `docs/working/questions.md`, `docs/working/questions-archive.md`, `docs/working/watching.md` (Q-301, Q-334)
- `test/scripts/build-loop-orchestrator.bats`

## For the dev cycle

- The step lands in `skills/dev-cycle/SKILL.md` step 9 and the Rules' "Attention is the budget"; it reaches cycle sessions once the skills are next installed (step 0.1's image-lag entry lists `skills/dev-cycle/` as gate code).
- The roadmap's Next item (e) and its Ideas entry can move to Done once this merges.
- Follow-up idea (final review pass 6, security): ship the write check's snapshot hashing and run-folder removal as one tested script under `scripts/` that reads `git ... -z` itself, so no run writes it from prose (constraint S4). Outside this brief's files.
- No owner question: the brief settled every choice, and D1-D3 each had a dominant option.
