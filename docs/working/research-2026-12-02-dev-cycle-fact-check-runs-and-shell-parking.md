# Research: dev-cycle wording for the Fact-check runs line, shell parking, and what the land carries

Brief: `docs/working/briefs/2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md` (dispatched at 2493f38d).
Workflow: research-plan-implement, no plan gate; then pr-prep's review-fix loop.

## What was read (criterion 1)

- `skills/dev-cycle/SKILL.md` at 2493f38d: the Rules' D13 bullet ("Its own directory and worktree") and d6 bullet, step 0.3's two-call removal, step 4's out-of-loop landings list, step 7's `rubric` paragraph and merge-entry body, the "How it was reviewed" paragraph, step 9's land steps 1 to 4.
- `scripts/lib/rubric-check.sh`: `rubric_lines`' header (the `fact-check-runs PATH: RUNS` kind and its five forms) and the `echo "rubric $a: fact-check-runs $p: $fcr"` line; `rubric_parse`'s `runs` record.
- `scripts/build-loop.sh`: `--land-cycle`'s header (carry, restore, `restored PATH`, refusals), `edits()`, `restored()`, `land_cycle()`; the build-loop prompt line about `Fact-check runs:`.
- `docs/working/research-2026-11-26-code-review-every-pass.md` (its decision on how the check reports the line) and rubric rows A1, C20, C30, C31 in `docs/reviews/code-review-rubric-*code-review-every-pass*.md`.
- `docs/working/research-2026-12-01-land-carries-safe-edits.md`, "For the dev cycle" (the sentence to add).
- `docs/working/research-2026-11-20-loop-start-dir-research.md`, "For the dev cycle" (option 2 is the fallback).
- `docs/roadmap.md`, the two Now items the brief names, and `docs/constraints.md`.
- `test/scripts/build-loop-orchestrator.bats`: the d6 one-line pin, the D13/two-call removal test, and the "How it was reviewed" test with its kind-word guard.

## Findings

1. The gate prints `rubric BRIEF: fact-check-runs PATH: RUNS`, RUNS being a count with "(the loop's own count, not checked)", `missing (...)`, `malformed line N: ...`, `repeated on lines ...`, or `unread: ...` (a form the parser never produces today). It prints none for a file with no red or amber table, so the skill's "`unread` lines alone" rule still holds (row A1 (a), fixed at the time).
2. The skill had no clause for that kind (row A1 (c)), and its final-message rule "names each one but `clean` and the docs-only `none`" would name every count on every merge (row A1 (b)). The step 4 landings list (the digest's section 6b, which sources the same lib) lists the kinds and lacked it. The orchestrator test's kind-word guard said so in a comment, waiting for this unit (row C20).
3. D13 said every command names its checkout as `cd WT && …`, which moves the shell into WT whenever the command succeeds; the cycle later removes WT, and a loop started from that shell loses one call (watch Q-338, which fired 2026-11-26). Parking the shell and using subshells has held for four of four loops (roadmap, 2026-12-01 line). The d6 line in the Rules was the only other literal `cd WT &&` form.
4. Step 9 step 4 still said the land "refuses while it has tracked edits", false since eb75f60e (Q-396): `--land-cycle` carries edits at paths the merge leaves alone, restores an unstaged edit at a changed path when its bytes are the landed blob or `questions.sh archive`'s output (printing `restored PATH`), and refuses other edits at changed paths, unmerged paths, renames from changed sources and a lossy archive restore, naming each path.

## Design choices

No choice here had three or more viable options that differ on a tradeoff axis worth a divergent-design pass beyond the one below; each smaller one gets a line.

- **What the final message does with a `fact-check-runs` line** (three options: name every one, name none, name only the ones that are not a count). Path A: name only those that are not a count. Naming every one adds a line per merge to the owner's read (S10, row A1 (b)); naming none hides the only signal the line carries (a loop that did not report its runs). The well-formed count still goes in the record and merge entry through the "How it was reviewed" line.
- **The clause's wording**: "fact-check runs per pass in PATH: WORDS" (PATH added in review pass 1, rubric row C1, as every sibling clause names its rubric), WORDS the line's own words after the PATH. One clause for all five forms, so a new form needs no new wording, and the gate's "not checked" travels with the count (row C5 of the earlier loop: the count must not borrow the gate's authority). The name `fact-check-runs` stays (row C30 asked only that the skill word it).
- **Shell parking**: rewrite D13's last sentence rather than add a bullet (S3, one source); park with a bare `cd WTB` call once step 0.3 prints WTB; every checkout command in a subshell; the d6 line becomes `( cd WT && bash … )` so the Rules do not contradict themselves. Step 0.3's own bare `cd WTB` before each removal stays: it re-parks after anything that moved the shell, and changing the removal form is out of scope. Residual (review pass 1 security finding 1; corrected in the final pass, where the fact-check refuted "no park spot avoids this"): WTB is `.worktrees` inside MAIN_WT, so a loop's Bash call that slips its `cd DIR &&` runs git against MAIN_WT's checked-out branch (normally `main`) for the whole iteration, not only after a removal as before, with no gate on it. Detection is partial: step 0.2's main-log lists a commit it makes on main (`other`, or `answers` if it only adds owner answers files or answer lines to the questions files), and step 4 files it for post-hoc review only when it touches `skills/`, `workflows/`, `scripts/` or `hooks/`; a checkout, reset or stash in MAIN_WT is not detected. Revisit trigger: a main-log `other` line or an out-of-loop landing traced to a loop's slipped command; then option 2 of `docs/working/research-2026-11-20-loop-start-dir-research.md` replaces parking.

┌─ DECISION: where the orchestrator's shell is parked (final review pass) ─┐
Options: [1] WTB itself (the brief's rule, done by hand since 2026-11-26); [2] a detached "park" worktree under WTB that lives all session, where git resolves to its own detached HEAD, so a slipped commit lands there and not on `main`; [3] option 2 of the loop-start research: keep the shell in WT and move each worktree removal to the next iteration.
- [1] meets every hard line; four of four loops lost no call (roadmap, 2026-12-01 line); two sentences (S2). Its cost is the residual above.
- [2] narrows that residual, but it is one more worktree to create every session and remove at its end, and that removal is the removed-directory hazard this rule exists to end (S10: nothing left to clean up); it adds steps and skill lines (S2, S8). A plain slipped checkout or reset there moves only the park worktree's own HEAD (executed in the delta review pass); only ref-writing commands (`checkout -b`, `branch -f`, `stash`) still touch shared refs. No measurement says slips happen.
- [3] is the brief's named fallback, for when [1] fails its observable; it changes the removal schedule and holds a worktree's disk an iteration longer.
No clear winner (Path C), tentative pick [1]. [2] removes most of the residual, including the undetected checkout and reset; [1] costs nothing new. Tiebreaker: the brief names [1] as the rule to write, it is measured (four of four), and the residual needs an honest slip, which S1 weighs against [2]'s recurring removal and extra prose; [3] waits on [1]'s observable failing. The question goes to the owner in the ready marker.
└──────────────────────────────────────────────────────────────────────────┘
- **The land sentence**: replace the stale clause in place with the research doc's sentence, shortened, and point to the full refusal list in `scripts/build-loop.sh`'s header (S3; review pass 1, rubric row A3, moved the pointer to `--merge`'s refusals, which `--land-cycle` applies: link the script's header, do not restate it). Whether this refusal should file a `you: terminal` entry like `main-checkout-files` (the land research doc's open point): not decided here; it stays a stop the final message explains, the status quo (S5, S10, and out of the brief's Goal).
- **Step 7's `--merge`** prints the same `restored PATH` lines; the brief limits item 3 to step 9, so step 7 is left alone and named below.

## Gotchas

Failure-pattern grep: FP-076, FP-119, FP-169, FP-196
(grep: `grep -inE 'removed-worktree|cwd|shell-dir|lag|skill-wording|prose-|fact-check-runs|restored|tracked-edit|carries' docs/failure-patterns.md`)

- FP-119 (dropping a flag left the whole suite green): each new pin was run against the skill at 2493f38d and fails there (tests 1, 16, 17 and 18 of the `SKILL.md` filter), so none is vacuous.
- FP-196 (prose told an agent to put gate-printed paths in a host paste, and the gate prints `?` for an unsafe path): the land sentence has the final message quote `restored PATH` lines, never paste them, so a `?` is harmless there.
Failure-pattern skip: the fix(...) commits are review fixes to wording and a test comment (a pointer one hop short, a clause missing its PATH, a rule wider than meant, a grep narrower than its comment), with no new symptom-cause pair worth a library entry.

- FP-076 and FP-169 matched on keywords only (`cwd`, `prose-`) and bear on nothing here.

## Plan (as built)

1. `skills/dev-cycle/SKILL.md`: D13 sentence, d6 line, step 4 kinds list, step 7 final-message rule, the "How it was reviewed" clause, step 9 step 4. Net +8 lines as first built (19 added, 11 removed); review fixes changed words, not lines.
2. `test/scripts/build-loop-orchestrator.bats`: d6 pin updated; D13 pins for parking, the subshell and no bare `cd WT &&` anywhere; the clause, the final-message rule and the landings list pinned; the kind-word guard's comment rewritten and `fact-check-runs` added to the printed-words list; a new test for step 9's land sentence that also checks the gate still prints the words it quotes.

## Tests

Before review, at 894e2717: `bats test/scripts/build-loop-orchestrator.bats` through `scripts/run-tests.sh` (62 ok, exit 0); the other suites that read the skill (`test/questions-doc.bats`, `test/scripts/build-loop-check.bats`, `build-loop-free.bats`, `build-loop-health-prep.bats`, `convention-migrations.bats`: 194 ok, exit 0); `scripts/hermeticity-lint --root .` (exit 0); `scripts/health-check.sh` (exit 0). `scripts/confine-tests.sh --probe` exits 3 ("confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."), so the runs above rely on `scripts/run-tests.sh` plus the hermeticity lint. Later runs are in the review rubric, `docs/reviews/code-review-rubric-2026-12-02-feat-dev-cycle-fact-check-runs-and-shell-parking.md`, and the ready marker.

## For the dev cycle

- Step 7's `--merge` prints `restored PATH` lines too (same `land`), and the skill does not say to quote them; a one-sentence rider for the next unit that changes step 7.
- `scripts/d6.sh`'s header still quotes the skill's call as `cd CHECKOUT && bash /opt/claude-workflows/scripts/d6.sh SCRIPT ARG...`; the skill's form is now `( cd WT && … )`. Nothing parses the comment. A one-line rider for the next unit that changes `scripts/d6.sh` (gate code; this brief puts `scripts/` out of scope).
- Parking the shell in WTB means a loop's command that slips its `cd` runs git against MAIN_WT's branch (residual and decision under "Design choices" above); watch the main-log for it.
- Owner question (tentative pick [1], in the ready marker): where should the orchestrator's shell wait during an iteration?

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] .worktrees itself (pick)** | as merged: a bare `cd WTB` | nothing | a loop that forgets its `cd` commits on main or moves MAIN_WT unseen |
| **[2] a detached park worktree** | one session-lived worktree under .worktrees, made at step 0.3 | none; a few skill lines and one removal at session end | that end-of-session removal can cost a loop one call |

- The land research doc's open point stays open: whether a land refused for tracked edits in the main checkout files a `you: terminal` entry like `main-checkout-files`, or stays a stop the final message explains (status quo, kept here).
- The roadmap Now items "keep the orchestrator's shell out of the iteration's worktree" and "dev-cycle wording for the rubric's `Fact-check runs:` line" are done once this merges; the parking observable (no "no longer exists, so this command was not run" in loop transcripts) keeps running, and option 2 of `docs/working/research-2026-11-20-loop-start-dir-research.md` is the fallback if it fails.
