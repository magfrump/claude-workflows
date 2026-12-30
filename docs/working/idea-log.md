# Idea log

Seeds from any step of the dev cycle (`skills/dev-cycle/SKILL.md`, "Seeding is always on"),
one line each, unranked. Each `## Brainstorm` heading marks where a brainstorm read up to.

- Record host vs container in the usage log, so "sessions drift back to the host" and per-session denial counts become countable (signal: cycle 2026-10-02, decision 015 T4 and 014 T1 both "cannot tell" for lack of the field)
- Tune or act on the doc-freshness check: 7 of 7 tracked docs are stale, 0 fresh, one by 67 commits (signal: cycle 2026-10-02 health check, check 11)
- Fixtures for the skills that have none, dev-cycle first (signal: cycle 2026-10-02 health check, check 9 lists 10 skills)
- Replace or retire the dev-cycle idea source `docs/working/feature-ideas*.md`: its only file is a March 2026 DD whose survivors have mostly shipped (signal: cycle 2026-10-02 step 5, file last committed 2026-03-23)
- Bare `bats` in this container shows 5 false reds from the unset locale; `run-tests.sh` pins it, but subagents reach for `bats` directly (signal: cycle 2026-10-02 step 4, spot-check of 7387d8f1)
- Ask the author to adjudicate the ~6 Contested-Soundness rubric rows, the only way 028's precision-guard trigger can be decided (signal: cycle 2026-10-02 step 2, 028 T3 near threshold, "cannot tell")
- `guides/README.md` index line for cc-isolated-usage.md omits cc-push and the exit scan (signal: cycle 2026-10-02 step 4, spot-check of 7387d8f1)

## Brainstorm 2026-10-02

First brainstorm (none recorded before). Signals read: this cycle's steps 1–4, the seeds above,
the idea source `docs/working/feature-ideas.md` (nothing new: its survivors are built or
already on the roadmap), and the roadmap's existing Ideas. Surviving ideas, as filed in the
roadmap's Ideas:

1. Usage log records host vs container (seed 1). Changes: three decision triggers become decidable.
2. Freshness check: refresh the 7 stale docs or loosen the heuristic (seed 2). Flag for `divergent-design` if both are viable: refresh, tune threshold, or per-doc path narrowing.
3. Fixtures for dev-cycle and the other 9 unfixtured skills (seed 3). Waits behind Q-067 (report regeneration) for the report-dependent half.
4. Retire the stale idea-source row in `docs/dev-cycle.md` (seed 4). Changes: step 5 stops reading a finished DD.
5. Author adjudication of Contested-Soundness rows (seed 6). Changes: 028 T3 becomes decidable.
6. Do nothing on direction: Next already holds five user-ranked items and the open judgments; this brainstorm adds no re-ranking.

Dropped: seed 5 (bare-bats locale) as an idea on its own — the remedy is "use `run-tests.sh`", already the documented runner; noted in the cycle record instead. Seed 7 folded into the doc-drift brief.
- Let the orchestrator merge into main (a permission rule), or plan a human merge paste per cycle (signal: cycle 2026-10-14, the auto-mode classifier refused the merge of fix/t69-stage-race)
- Answered questions whose answer says "roadmap item next cycle" get no roadmap line unless the cycle copies it (signal: cycle 2026-10-14, Q-105 [3] and Q-106 [2] answered 2026-10-06, missing from the roadmap)

## Brainstorm 2026-10-14

Signals read: this cycle's steps 1–4b, the two seeds above, the idea source `docs/working/feature-ideas.md` (nothing new), the roadmap's Ideas and the plan's U5 items. Surviving ideas, as filed in the roadmap:

1. Orchestrator merge rights, or a standing human-merge entry (seed 1). Changes: whether a cycle can land anything without the user.
2. Dispatch the two 12-day-old briefs once `docs/constraints.md` exists. Changes: frees 2 slots.
3. Q-105 [3] and Q-106 [2] follow-ups go to Next 4–5 (seed 2, applied directly rather than filed as an idea).
4. Do nothing else: U5 files its own roadmap items (a)–(g), and adding more now would duplicate them.

- Give the three 2026-10-02 briefs `Branch:` lines or close them, so `--status` stops skipping them (signal: all three skipped as "no Branch: line"; they hold every slot)
- List unmerged `chore/dev-cycle-*` branches and the entry IDs they add in the digest (signal: Q-162 to Q-177 lived only on `chore/dev-cycle-2026-10-15-0357`; `next-id` printed Q-149, which is in use)
- Prune worktrees whose branch is merged (signal: 35 registered worktrees, 12 on merged branches)
- Set a locale the image has, so the scripts stop printing setlocale warnings (signal: three `LC_ALL` warnings on every D6 call)

## Brainstorm 2026-10-15

Triggers: roadmap Now holds 0 items ready for a brief; 13 days since the last brainstorm.

1. Close or migrate the pre-handoff briefs (seed 1). Changes: frees the 3 slots for dispatch once U5 lands.
2. Show unlanded cycle branches in the digest (seed 2). Changes: no parallel stream of asks goes unseen; next-id stops colliding.
3. Prune worktrees on merged branches (seed 3). Changes: smaller reader set for the import walks, less disk.
4. Fix the image locale (seed 4). Changes: cleaner gate output.
5. Do nothing on direction: Next keeps the user's order. Q-178 (land the 0357 stream) is the step that unblocks the most.
- The digest flags roadmap Now items whose named branch or commit is already on main (signal: cycle 2026-10-17, 8 of 11 Now items had landed in f265d7f2 and fbe67674 two days earlier and still read "waits on Q-162's paste")
- Measure the D6 block's share of an orchestrator iteration's tokens before the light-pass decision (signal: cycle 2026-10-17, about 30 D6 calls of ~55 pasted lines each in one iteration; bears on Next 7, Q-154)
- Briefs for enforcement-file bugs carry the host check in the ready marker, as the Q-096 brief did (signal: cycle 2026-10-17, roadmap Next 3 needed a `Live-verified: no` route to be briefable)

## Brainstorm 2026-10-17

Triggers: roadmap Now held 0 items ready for a brief (every listed item had landed or waits on an open entry).

1. Brief the two Next items whose choice is made and needs no open entry: Q-146 [1] (Next 6) and the `cc-isolated --profile` bug (Next 3). Changes: two build loops start now that `docs/constraints.md` exists.
2. Digest check for landed Now items (seed 1). Changes: Now stops reading stale between cycles.
3. Measure the D6 paste cost (seed 2). Changes: gives Next 7 (Q-154) a number.
4. Do nothing on direction: Next keeps the user's order; items 1, 2, 4, 5 and 7 wait on open entries or settlement.
- Re-read the three 2026-10-17 review briefs under the self-merge policy now set, so a future fix of the same shape is briefed `Policy: self-merge` with `Paths:` (signal: cycle 2026-10-20, `--settings` prints `policy self-merge set` while every open brief reads `Policy: review`)

## Brainstorm 2026-10-20

Triggers: roadmap Now holds 0 items ready for a brief (all three wait on open entries); the three In flight loops are ready and wait on merge entries Q-195, Q-197, Q-198, open since 2026-10-17.

1. Do nothing on direction: the binding constraint is the four open merge and host entries (Q-195 to Q-198), not missing work. Changes: no new asks while those wait.
2. Brief new fixes under the self-merge policy (seed 1). Changes: a fix whose paths are off the floor and the never globs lands without a merge entry, so it costs no attention.
3. Doc freshness now reads 8 of 8 stale (health check 2026-10-20; the roadmap item says 7). Changes: the existing divergent-design item gets its current count; no new item.

## Brainstorm 2026-10-20 (iteration 2344)

Triggers: roadmap Now holds 0 items ready for a brief once this iteration's two briefs moved to In flight (Q-168 holds on Q-171 [2]).

1. Check that code review follows decision 031's k policy (k=3 on the first fact-check, k=1 in review-fix iterations, a clean final pass). Signal: the user's feedback note of 2026-10-20 (`docs/human-author/feedback-10-20-26.txt`, untracked) observes k=3 on every pass. Changes: shows whether the skill text or the agents drift from 031; re-evaluating k itself stays deferred (ask first).
2. Count each cycle's overhead against feature work: lines and commits the cycle lands versus feature merges in its window. Signal: the same note says the dev cycle spends more on verification overhead than on features. Changes: gives Q-154's light-pass question and the feedback a number.
3. Do nothing else: two briefs dispatch this iteration; the rest of Next waits on Q-174, Q-175 or settlement.
- `cc-isolated --register` with no `--profile` exits 1 where log row 58 says usage errors exit 2 (signal: cycle 2026-10-20-2344 step 2, cc-isolated.sh after c80fec22)
- Let the dev cycle close an `agent` entry it has verified done on main (a dated done line plus a status the archive moves), instead of leaving it for the user (signal: cycle 2026-10-25, Q-092, Q-096, Q-110 and Q-160 verified done but left OPEN because `--cycle-diff` refuses a Status flip without `--answered`)

## Brainstorm 2026-10-25

Ran because roadmap Now held 0 items ready for a brief (Q-168 is held; its first step is already briefed). Sources: this cycle's signals, this log and roadmap Ideas (`docs/dev-cycle.md` lists no idea sources).

- Let a brief continue an existing hand branch (a `Base:` line naming its commit), so authorized work like Q-106's iteration 4 can take a free loop slot (signal: Q-174 [1] authorized iteration 4 on 2026-10-22, no commit since, and one slot sat free in iteration 2026-10-26-0027 because briefs require a new branch)
- Skip step 1's health check when every non-chore line on main since the last pass is a gate merge that touched only `docs/` (signal: iteration 2026-10-26-0027 re-ran the full health check because of 4388056e, a docs-only approved merge)
- Give the interview profile a hermetic bats test of preflight's ancestor loop (fake HOME; stubbed claude, curl and nvidia-smi) (signal: the step 4 spot-check of be464869 found no test covers `profiles/interview/`, and the check counts the exclude key's presence as coverage)
- Do nothing else: two loops are running and two merge entries (Q-217, Q-218) wait on the user (signal: queue state this iteration)
- `questions.sh check` refuses an entry whose Status is ANSWERED but which has no line the answer reader accepts (`Q-NNN:` or a bold `**Answer…:**` label), naming the accepted forms; and merge entries print the exact answer line to write (signal: the owner's 6b490257 recorded Q-224 and Q-225 as plain `Answered: [1]`, which `--check-answer` reads as `unrecognized`, so two approved merges waited a round)
- `build-loop.sh --cycle-diff` should refuse a chore commit that removes a brief's `Status:` line or empties an open brief (signal: 2342b0a4 truncated `docs/working/briefs/2026-10-29-questions-doc-bats-lint.md` to its `Dispatched:` line and `--cycle-diff` printed `ok`)
- Find why the nested health check once flagged `test-strategy: missing 'description' field` (tests 198, 199, 208 of the 2026-10-29-2003 run at eecf0268) when the outer check passed the same file and a rerun of both tests passed (signal: a one-off red health check with no code change)
- The skill-frontmatter health check flakes on more than one file: a build loop saw `user-testing-workflow: missing 'name' field` once on its branch, and passed 200 of 200 repeats (signal: the unit 2 loop report, 2026-10-29, and the 2003 iteration's `test-strategy` flake)
- A third one-off health-check failure in a day: `test/scripts/build-loop-check.bats` "the ancestor listing skips a file that vanishes" failed once on the harness-feedback branch and passed alone and on the next full run; collect the flakes in one place and find whether load or a shared resource is the common cause (signal: the harness-feedback loop report, 2026-10-29)
- A fourth load flake on 2026-10-29: `test/scripts/dev-cycle.bats` test 37 "--check-fix allows only existing docs/ and README.md files" failed once in a full-file run with two loops running and passed alone (signal: the post-merge check of Q-233)

## Brainstorm 2026-10-29

Ran because 10 ideas were seeded since the 2026-10-25 brainstorm. Sources: this cycle's signals, this log, roadmap Ideas, and `docs/working/feature-ideas.md` (the one idea source `docs/dev-cycle.md` lists; unchanged since 2026-03-23, nothing new in it).

- Diagnose the skill-frontmatter flake (two seeds above): briefed as `docs/working/briefs/2026-10-29-skill-frontmatter-flake.md` (signal: two one-off missing-field reports on 2026-10-29; the vanish research found no shared cause)
- The four load-flake seeds above are two causes, not one: the vanishing-file case is fixed (431397bf); dev-cycle.bats test 37 waits on whether it recurs now that the vanish cause is known (signal: the vanish research's Cause section)
- Run step 1's health check on a clean checkout of main, not on WT (signal: this iteration's health check failed only on a stale index from the orchestrator's own mid-run edit)
- Free a merged loop's worktree (signal: 15 merged branches `branch -d` refused, each held by a finished loop's locked worktree)
- Name the 2026-10-30 `LEGACY_BEFORE` cutoff before the old skill files an `agent` entry past it (signal: unit 3 unmerged, cutoff tomorrow)
- Divergent design's table: separate hard fails from soft costs (signal: a third drift finding of the same class, 6ee39f24)
- Do nothing more: the owner holds the image release review and Q-234; unit 3 is back with its loop (signal: queue state)
- Harness friction, dev-cycle skill (the D6 block): pasting the 56-line block whole into every `build-loop.sh`/`dev-cycle.sh`/`questions.sh` call (about 40 calls in two iterations) costs more context than any other step; this session ran a sha256-checked scratch copy instead. A shorter fixed form, such as a root-owned wrapper in the image that the skill names by absolute path, would keep the same trust properties (signal: session 2026-10-29/30, iterations 0035 and 0100)
- Harness works, `--cycle-diff`: it refused iteration 0100's `Asked: Q-235@…` line on a brief, because a merge entry is found by its heading, not by an `Asked:` item. Step 7's prose read as if every filed entry adds one; the gate caught the misreading before it landed (signal: iteration 2026-10-30-0100, `refuse docs/working/briefs/2026-10-29-questions-owner-only-unit3.md: its first Asked: line adds Q-235@…`)
- Harness friction, the Bash write-guard hook: it blocked a quoted heredoc appending a questions entry to `docs/working/questions.md` because the entry's text named the global instructions' file path in prose. The Edit tool worked. A guard that keys on the destination path rather than on words in the content would skip this (signal: iteration 2026-10-30-0100, "PreToolUse:Bash hook error: Bash write that names a protected policy file")
- Harness friction, the orchestrator's wait: a build-loop subagent that pauses on its own background work sends an interim task notification, which wakes the loop with nothing to collect. Twice this session; each cost a turn (signal: iterations 0035 and 0100, "is waiting on its own background work")
- harness feedback, dev-cycle digest (questions.sh open) (fails): digest-misses-watching-file: section 3 printed "None open" while `watching.md` held three OPEN `deferred` entries (Q-058, Q-079, Q-091). The image's `cmd_open` runs `parse_entries "$LIVE"` only, and `dev-cycle.sh` filters that... (signal: harness feedback philosophy-research F-001, docs/working/feedback/philosophy-research.md)
- harness feedback, dev-cycle path rules vs. the global harness-feedback instruction (friction): cycle-cannot-create-feedback-file: the dev-cycle skill lets an in-cycle fix edit only a file that `--check-fix` prints `ok` for, and `--check-fix` refuses every new file. So the cycle could not create the file. The finding went to t... (signal: harness feedback philosophy-research F-002, docs/working/feedback/philosophy-research.md)
- harness feedback, dev-cycle step 5 (brainstorm) (friction): brainstorm-refires-same-trigger: "Roadmap Now holds 0–1 items ready for a build brief" fired again in the second iteration with Now unchanged, so the brainstorm ran twice on one day for one signal. The second added one idea, and t... (signal: harness feedback philosophy-research F-003, docs/working/feedback/philosophy-research.md)

## Brainstorm 2026-10-29 (iteration 2026-10-30-0136)

Ran because the digest counted 14 seeds since the last brainstorm heading; 7 of them are that brainstorm's own lines, so the count inflates itself. Sources: this log (the four harness seeds and the three philosophy-research seeds), roadmap Ideas, and `docs/working/feature-ideas.md` (unchanged since 2026-03-23).

- Count only seeds above a brainstorm's own lines, or stop writing a brainstorm's ideas under its heading in the seed shape, so the 10-seed trigger does not count its own output (signal: this iteration's 14 includes 7 brainstorm lines; philosophy-research F-003, the brainstorm re-firing on one signal)
- Fire the "Now holds 0-1 ready items" brainstorm trigger only when Now changed since the last brainstorm (signal: philosophy-research F-003)
- Let the cycle create a project's `docs/harness-feedback.md` (through `harness-feedback.py init`) and append entries in-cycle, in projects other than claude-workflows (signal: philosophy-research F-002, `--check-fix` refuses every new file)
- Release soon after Q-235 merges: repos that already ran `questions.sh migrate` have a digest blind to their watches until the image carries unit 3 (signal: philosophy-research F-001)
- The D6 block as a fixed, root-owned wrapper the skill names by absolute path (signal: this session's D6 seed)
- Do nothing more now: three merge entries (Q-235, Q-236, Q-237) wait on the owner, and no loop is running (signal: queue state)

## Brainstorm 2026-10-29 (owner: friction and engagement)

Full text: `docs/working/brainstorm-2026-10-29-friction-and-engagement.md`.

- Tier gate merges by risk; only enforcement-changing ones stay owner entries, the rest self-merge with ⚑ (signal: 19 of 19 archived merge entries approved, none dropped or changed)
- One batched merge entry per cycle with merge-all / all-but / hold-all options (signal: Q-235, Q-236, Q-237 open at once)
- Merge and release in one answer: a gate merge option that also yields the release paste (signal: merged gate fixes inactive until install.sh, Q-230 at 014e5219)
- Image-lag entry as release notes: chore lands collapsed to a count, ⚑ self-merges first (signal: Q-227 lists 27 commits, its one ⚑ is item 23)
- One land per iteration instead of two (signal: paired chore merges per iteration on main)
- Stamp the harness image version in the digest and let migrations require a minimum image (signal: philosophy-research F-001)
- Collect projects' harness-feedback files at release time from the host (signal: hand copy staged at the wrong path, 2026-10-30-0116)
- `questions.sh paste`: one dependency-ordered script from every open `you: terminal` entry (signal: five terminal entries open, oldest Q-084 from 2026-09-27)
- In self-merge projects, the first digest after a new image prints the behavior changes that apply there (signal: F-001, F-003)
- A reserved security channel (route, marker or notification) used for nothing else (signal: owner asks for a non-habituating path for security warnings)
- Track owner asks per week and the default-answer rate; propose moving a class off the desk when it is always [1] (signal: S1)
- Weekly "what changed in your harness" digest that asks for nothing (signal: owner awareness request)
- Sampled weekly review of one random self-merged change in place of per-item approval (signal: S1)
- Entries open 21+ days get one forced close/convert/re-ask choice (signal: open entries from 2026-09-26)
- Zero recurring warnings: a warning printed on every run is a bug (signal: setlocale lines on every D6 call)
- Owner entries name in line one what would differ on "no", and for gate merges what an attacker would want from the code (signal: owner-entry clarity memory)
- Quarterly threat-model walk-through of Q-103's residuals (signal: owner awareness request)
- A brief split checks shared append-only ledgers (decision-log rows) and shared SKILL.md passages, not just file ownership, before calling units parallel (signal: units 2 and 3 both conflicted with unit 1 at merge, Q-246, Q-247)
- Re-sample the three critic personas, or loosen the 180-day threshold (signal: health check 2026-11-03: ai-personas, cowen and yglesias personas 184 days since sampled)

## Brainstorm 2026-11-05

Ran because the last brainstorm was 7 days ago (2026-10-29). Sources: this cycle's signals, this log, roadmap Ideas, and `docs/working/feature-ideas.md` (the one idea source `docs/dev-cycle.md` lists; its entries are old and none matched a current signal).

- The skill's identity check reads `git config` only, so it reports none in a session whose identity comes from `GIT_AUTHOR_*` and `GIT_COMMITTER_*`, which the gate's own check accepts; `git var GIT_AUTHOR_IDENT` would answer both (signal: iteration 2026-11-05-2347, config empty, identity real)
- The image-lag paste pins M, but the cycle's land moves main past M in the same iteration, so its check always fails on a checkout at main's tip; pin the last gate-code commit, or have the paste accept any first-parent descendant with the same gate code (signal: Q-252's text said "bring the checkout to main", which could not pass)
- Skip the health rerun when every `other` commit touches only `docs/` (signal: adb22f4d, a docs and questions commit, cost a full health run)
- Record why a free slot stays empty: three iterations wrote "not briefed this iteration" with the queue under its slots and no reason (signal: cycle-2026-11-03 steps 8)
- Free a merged loop's worktree, now 28 merged branches held (signal: `branch -d` refused 28 of 28 this iteration; seeded 2026-10-29 at 15)
- Do nothing more on merge friction until the trial's feedback is in: T1-T7 end about 2026-11-06 (signal: Q-252 and Q-253 both wait on the owner, and A1/A3/A10 are held for that feedback)
- Name the running trials in every final message while a trial is on, since the trial doc is the only surface and nothing brings it to the owner (signal: owner asked on 2026-11-05 how to see which trials are running)

## Brainstorm 2026-11-06

- Give a decision's runtime-log trigger a readable route (signal: decision 039's trigger names an untracked `/run` log that `--check-path` always refuses)
- Keep a list of things waiting for a release, read when the image-lag entry closes (signal: Q-241's item planned to ride on Q-252's next rewrite; the release came first)
- Give a trial a closing step (signal: the trial week reached its end date with feedback on only part of T1-T7)
- Do nothing else until Q-259 and Q-260 are answered (signal: all three briefs wait on the owner, and the queued skill ideas edit passages Q-259 rewrites)
- Give the trial doc and the weekly digest a path the cycle land may write, or fold them into the record (signal: the end-of-trial reading went to the roadmap because `--check-fix` refuses `docs/working/`)
- Generate the questions file's route table from `questions.sh`'s route list (signal: it listed the retired `agent`, `trigger` and `deferred` routes for days after decision 040)
- Re-dispatch a loop after a merge conflict without asking the owner (signal: Q-243 and Q-244's conflict cost six asks for two branches; merge-friction record, section 12)
- Say in the skill that a batched answer to named merge entries counts, as the trial doc asked if T3 was kept (signal: T3 kept, no such text; merge-friction record, section 12)
- Decide what backs up the release entry as the check on self-merged scripts, now that the owner says they do not read it closely (signal: T1 feedback against `docs/dev-cycle.md`; merge-friction record, section 12)
- Narrow the policy-file hook, which refuses Bash commands that only name the instruction file beside a redirect or a `.claude` path (signal: it blocked this cycle's brief writing, and the gloss-rule loop's read-only work)
- Delete the old Reader roots and Reader homes lines from `docs/dev-cycle.md` (lines 63 and 65), a file only the owner writes: `--settings` prints `readers ignored` on every call, which T7 counts as a bug (signal: iteration 2026-11-07-2324's `--settings` call)

## Brainstorm 2026-11-10

Ran because roadmap Now held one item ready for a brief and had changed since the last brainstorm (2026-11-06). Sources: this iteration's signals, this log, roadmap Ideas, and `docs/working/feature-ideas.md` (the one idea source `docs/dev-cycle.md` lists; a March 2026 design doc whose survivors have shipped, and none matched a current signal).

- Total what each dev-cycle iteration costs and how many were quiet, so the owner can decide the light pass of Q-154 (signal: iterations 2026-11-08-0036, 2026-11-08-0600 and 2026-11-10-1902 each re-decided 28 triggers with only cycle lands between them, and none fired; briefed)
- Give `scripts/confine-tests.sh` a first bats test before the sandbox merge makes it live (signal: the confine-tests research at be12889c found no test, and watch Q-161 revives confinement when Q-125 merges; briefed)
- Retarget the deferred review re-evaluation (review k, the lite review, A8) at the model now in use, and still ask before running (signal: the record's `Model:` line changed from `claude-opus-5-5` to `claude-fable-5-2`)
- Ask the owner once for the deep audit's scope and timing instead of listing its triggers in every final message (signal: the task has fired in most cycles since 2026-10-02 and never run; filed as Q-269)
- Give the skill a portable way to pass a list of names to a check, such as `xargs CHECK < FILE` (signal: this iteration ran in zsh, which has no `mapfile`, and the session's safety check refused zsh's array form)
- Move finished history out of roadmap Now (signal: the digest counted 9 Now items and one was ready to brief)
- Do nothing more on merge friction (signal: Q-267 and Q-268 have waited three days, and watch Q-262's wait condition needs a median over 48 hours for two weeks running)
- Look at `test/rubric-selection.bats` "emits nothing when two candidates tie" as a load-sensitive test (signal: the cycle-overhead loop's health check failed it once while reviewers and another loop's bats ran, then passed it 3 of 3 alone and in a full rerun)
- The batch-routing reminder hook fires on a subagent's hand-back report, which is not a user message and holds no list of asks (signal: iteration 2026-11-10-2013 began on such a report and got the reminder)
- Say in the skill what a fallback wakeup does when no loop has finished: check and wait, or run an iteration (signal: three wakeups on 2026-11-10 checked the loops and re-armed without an iteration, and the cycle-overhead doc counts 5 earlier wakeups that ran none)
- Keep a trigger's corrected evidence from being lost when later iterations rewrite the verdict list (signal: the cycle-overhead doc found the log row 57 correction of 2026-11-05-2347 gone from the next two full lists, and 27 of 72 full iterations wrote one "as at" line)
- Record tokens per iteration, starting with what task notifications already report for each build loop (signal: Q-270's option [4]; the cycle-overhead doc found no token count in the repo)
- Keep a test or probe that starts an interactive shell from writing the sandbox's shell history: unset `HISTFILE` in the test helper or the build-loop prompt (signal: the skill-fixes loop's paste tests overwrote `/commandhistory/.bash_history`, 503 lines, the earlier content lost)
- Give the review-fix loop a way to get one more read when its last round changed gate code, instead of ending at its cap with an unread fix (signal: Q-271's paste changed shape in each of three rounds and the third shape went to the owner unread)
- Size a brief against what its review will cost, not only its line count: three small units today each spent 1.3M to 2.0M subagent tokens on review (signal: the loops' own reports for the skill fixes, the confine-tests test and its fix; Q-270's option [4])
- Read a hard constraint whole when a brief cites it: the confine-tests fix brief quoted H2's "names what went unenforced" and left out "refuses" (signal: Q-272, raised by the loop's security review)
- Let models answer their own questions from the repo's docs, measured first (signal: the owner's request of 2026-11-11; Q-272 was answerable from hard constraint H2; on the roadmap, step 1 briefed)

## Brainstorm 2026-11-11

Ran because 10 ideas were seeded since the last brainstorm (2026-11-10). Sources: this log's ten seeds and this iteration's signals; `docs/working/feature-ideas.md` was read on 2026-11-10 and has not changed. Seven went to roadmap Ideas, two were already acted on (the self-answering plan is Now; the cycle-overhead numbers are Q-270), and one is dropped below.

- Do nothing about "move finished history out of Now" as a separate item: step 6 can do it whenever an item is fully merged (signal: seeded 2026-11-10 from the digest's count of 9 Now items)
- After a release that changes what sessions run, the first cycle on the new image checks the watches that waited on it (signal: Q-161 and Q-098 both wait on Q-273's install, and nothing but their dated notes says so)

- Have an owner entry name the doc that bears on it when one does (signal: the self-answer measurement at fd325a74 found about half of the in-part entries did not; it shortens an entry even where it cannot remove one)
- Fix the docs that contradicted each other before adding any lookup over them (signal: the same measurement: 6 entries exist only because two docs disagreed, and 4 where a doc named a different answer than the owner's)
- A docs-only measurement unit cost about 2.5M subagent tokens in readers and reviewers (signal: the self-answer loop's report; feeds Q-270's token question)
- Step 4's drift check counts a soft-line prune only when the pruned option would otherwise have won, so a ranking loss stops reading as drift (signal: the constraint-drift audit found four of six flags were only wording, research-2026-11-11-constraint-drift-audit.md)
- If cycle tokens matter, look at build-loop cost (75% of cycle tokens; median 1.88M weighted per dispatch) before orchestrator steps (signal: research-2026-11-11-cycle-token-cost.md)

## Brainstorm 2026-11-12

Ran because roadmap Now holds at most one item ready for a brief (the D12 doc item, held to ride a review unit) and Now changed since the last brainstorm heading. Sources: this log's five seeds since 2026-11-11 and this iteration's signals; `docs/working/feature-ideas.md` not re-read (unchanged since 2026-11-10). Three went to roadmap Ideas; "do nothing" is recorded here.

- Brief the research halves of the two sandbox-gap items now, as docs-only units: Q-277 names them as reading, but either answer to it needs the same research (signal: three build-loop slots idle for three iterations while both items' first step is a research and divergent-design pass)
- Brief the D12 doc item alone once it has waited a set time for a review unit that touches the decision log (signal: ready since iteration 2026-11-12-0741, and no such unit is queued or likely while the rest of Now waits on Q-277)
- Keep a release entry's live-check history in a working doc the entry links, so the release notes can be rewritten whole each iteration as step 0.1 asks (signal: iteration 2026-11-12-1944 rewrote Q-273's notes around four dated paragraphs and an answer line it could not touch)
- Do nothing with the idle slots: everything substantive waits on Q-277 or a host run, and a loop briefed only to fill a slot spends review tokens and an owner merge entry (signal: Q-277 open one day; the token-cost doc puts 75% of cycle tokens in build loops)
- harness feedback, PreToolUse hook (friction): hook-blocks-land-on-question-prose: The hook blocked Bash calls that named `CLAUDE.md` next to a `.claude` or home (signal: harness feedback belegarth-herald F-001, docs/working/feedback/belegarth-herald.md)
- harness feedback, dev-cycle `--cycle-diff` (friction): cycle-diff-refuses-asked-on-merge-entry: `--cycle-diff` refused the line each time, saying the question's heading was not (signal: harness feedback belegarth-herald F-002, docs/working/feedback/belegarth-herald.md)
- harness feedback, dev-cycle D6 block (friction): d6-block-run-from-a-copy: Three things. The auto-approve hook failed to parse 5 D6 commands that looped over (signal: harness feedback belegarth-herald F-003, docs/working/feedback/belegarth-herald.md)
- harness feedback, build loop dispatch (friction): build-loops-cannot-read-harness-files: The `Read` tool refused them, because the setting blocks reads outside the working (signal: harness feedback belegarth-herald F-004, docs/working/feedback/belegarth-herald.md)
- harness feedback, build loop `--merge` (friction): merge-floor-refuses-a-self-merge-brief: `--merge` refused 1 of 3 paths as not the brief's own file, and the brief fell through (signal: harness feedback belegarth-herald F-005, docs/working/feedback/belegarth-herald.md)
- harness feedback, permissions.additionalDirectories with harness symlinks (fails): added-guides-dir-still-refused-via-symlink: It still refused the guide with the same outside-the-working-directories message. (signal: harness feedback belegarth-herald F-006, docs/working/feedback/belegarth-herald.md)
- harness feedback, PreToolUse hook (web taint) (friction): web-taint-hook-asks-on-build-files: After one or two web searches, the hook asked for approval on each later write to (signal: harness feedback belegarth-herald F-007, docs/working/feedback/belegarth-herald.md)
- harness feedback, Bash working-directory check (friction): bash-refused-after-worktree-removed: The call was not run, with "the working directory no longer leads where it did" or (signal: harness feedback belegarth-herald F-008, docs/working/feedback/belegarth-herald.md)
- harness feedback, Agent tool worktree isolation (fails): agent-worktree-isolation-fails: Both Agent calls failed: Claude Code could not confirm that the repository's `.git` (signal: harness feedback belegarth-herald F-009, docs/working/feedback/belegarth-herald.md)
- harness feedback, Write tool in subagents (friction): subagent-report-file-write-refused: The Write tool refused both, saying subagents should return findings as text, not (signal: harness feedback belegarth-herald F-010, docs/working/feedback/belegarth-herald.md)
- harness feedback, Bash permission prompt (compound command) (friction): compound-read-of-home-claude-md-prompted: It prompted. The owner declined it, then said it was a misclick, and the session (signal: harness feedback belegarth-herald F-011, docs/working/feedback/belegarth-herald.md)
- harness feedback, sandbox egress firewall (fails): sandbox-egress-refused-dl-google-com: The proxy refused `dl.google.com` (`FAIL sni=dl.google.com` in its log), so builds (signal: harness feedback belegarth-herald F-012, docs/working/feedback/belegarth-herald.md)

## Brainstorm 2026-11-12

Trigger: 12 seeds since the last brainstorm (the herald ingest, 30eb0229). Signals: the sandbox rollback (7caea26d, Q-277 [3]), decision-log row 86's trigger firing on an install from 80b7dabe, herald F-001 to F-012.

- Brief one research unit for the sandbox's return covering all three requirements (worktrees, nested paths, the credential after a refresh): briefed this iteration (signal: Q-277 [3] makes worktree creation a third requirement; the earlier seed to brief the gaps' research)
- Add a sandboxed `git worktree add` line to the live check file (signal: the live check passed every line but three, yet the sandbox broke worktree creation, which no line tested)
- Make the by-hand worktree fallback the default for parallel-worktrees in cc-isolated (signal: herald F-009 and 7caea26d both saw Agent worktree isolation refused in the container)
- Have install.sh print the gate-code diff from the last release entry's M (signal: decision-log row 86's trigger fired: the image at 80b7dabe was installed outside Q-273's paste for 7b8b560a); filed as an agent item to look at first
- Triage the herald friction list as one grouped unit (signal: 12 seeds from one ingest, several about hooks this repo ships)
- Do nothing more with the slots this iteration: one research unit is enough while the sandbox design is open (signal: 75% of cycle tokens go to build loops, per the token-cost doc)
- A brief template line that a self-merge brief's research doc is `docs/working/research-STEM.md`, the name the gate reads (signal: iteration 2026-11-13-0143 wrote a brief naming another file in Paths:, caught only by reading the --start prompt)

## Brainstorm 2026-11-12 (iteration 2026-11-13-0254)

Trigger: Now changed since the last brainstorm (the owner added the cross-project board) and holds one item ready for a brief. Signals: the owner's board scope (host only, no LLM, answers back to each repo); the playtest proposal in Next.

- Brief the board's design unit now, the one ready Now item: briefed this iteration (signal: the owner's request, 2026-11-12)
- Let the board's answer write reuse each repo's `questions.sh` rather than a second grammar (signal: S3, and the proposal's own `questions.sh open` row); left to the design unit
- Do nothing more: the playtest waits on its own measurement, and the sandbox research is held on its lock (signal: queue 2/3 with no other ready Now item)
- The board treats a repo with no docs/working/ as not tracked, exit 0 (signal: Q-280 host run exited 1 on a non-project repo)
- Align the record template's 8. line with step 8's new rule, via a migration line (signal: Q-289's loop kept the old template wording)

## Brainstorm 2026-11-13 (iteration 2026-11-13-2237)

Trigger: Now holds no item ready for a brief and changed since the last brainstorm. Signals: this iteration's `--main-log` (an owner-answers commit read as `other`), decision 040's ask-count trigger, Now's remaining items all waiting on the owner.

- Record an owner's in-session answers given outside a cycle run through the cycle's `--answered` route (or a commit shape `--main-log` classes `answers`), not a hand branch (signal: 4306aa88, the owner's Q-281..284 answers recorded by hand, read as `other`, which made iteration 2237 a full cycle with a health run)
- Define what "a cycle" counts as in decision 040's "you: asks exceed ~5 per cycle for 3 cycles" now that a day holds many iterations: per day, or per full block (signal: 9 asks opened 2026-11-13, Q-281..289, counted as one cycle in iteration 2007)
- Do nothing more: the three in-flight briefs resolve this iteration, and every other Now item waits on Q-278, Q-285 or Q-286 (signal: queue and Now after step 7)
- harness feedback, dev-cycle step 7 (`--check-answer`) vs. this project's answer channel (friction): answers-file-not-read-by-gate: `--check-answer` reads answers only from `docs/working/questions.md` and its archive on the default branch, so all three still read `open`. The cycle cannot transcribe them, because `--answered` is... (signal: harness feedback philosophy-research F-004, docs/working/feedback/philosophy-research.md)
- harness feedback, dev-cycle answer intake (`--check-answer`, `--answered`) (friction): answers-read-from-questions-file-only: the cycle reads an answer only from an entry in `docs/working/questions.md` or `questions-archive.md` on the default branch, and only when its header reads `**Status:** ANSWERED` and it holds a `Q-... (signal: harness feedback philosophy-research F-005, docs/working/feedback/philosophy-research.md)
- harness feedback, `build-loop.sh --merge --approved` failure-pattern checks (friction): approved-merge-refused-by-newer-gate-rule: `--merge --approved` refused both on those gaps. The skill files that refusal as `stopped`, so each needs a second author answer (re-dispatch, Q-129 and Q-130), another loop run to add one or two p... (signal: harness feedback philosophy-research F-006, docs/working/feedback/philosophy-research.md)
- harness feedback, questions entry grammar (`you: judgment`) as the dev cycle writes it (fails): judgment-entry-buries-the-decision: the owner's words: "a horrible question, referencing a huge amount of other text without giving links/pointers for me to understand the text. D1–D16 are buried in an enormous markdown sheet, which ... (signal: harness feedback philosophy-research F-007, docs/working/feedback/philosophy-research.md)
- harness feedback, `build-loop.sh` self-merge floor (`docs/thoughts/` as a record) (friction): self-merge-floor-refuses-routine-research-output: the floor refuses every `docs/thoughts/` path as "the user's and the cycle's records". So each Lean brief became `Policy: review`, and each finished loop became a merge entry (Q-118–Q-121, Q-131, Q... (signal: harness feedback philosophy-research F-008, docs/working/feedback/philosophy-research.md)
- harness feedback, `build-loop.sh --prompt` / `--start` dispatch text ("never … merge") (friction): loop-may-not-merge-default-branch-in: the dispatch prompt says "never send your branch to a remote, merge, open a pull request or publish". Two loops read this differently on the same day: (signal: harness feedback philosophy-research F-009, docs/working/feedback/philosophy-research.md)
- harness feedback, `build-loop.sh --check`/`--merge` conflict refusal, with the dev-cycle `stopped` route (friction): generated-count-lines-conflict-approved-review-branches: a catalog follow-up that lands before a ready review branch is merged makes `--check` refuse that branch, and the skill files it as `stopped` for the owner. On 2026-11-02 that happened to regrade g... (signal: harness feedback philosophy-research F-010, docs/working/feedback/philosophy-research.md)
- harness feedback, `parallel-worktrees` workflow, subagent writes under `docs/` (friction): subagent-report-file-refused: the Write tool refused the file: "Subagents should return findings as text, not write report files." The same subagent's handoff under `docs/working/` was accepted. The report came back in the fina... (signal: harness feedback philosophy-research F-011, docs/working/feedback/philosophy-research.md)
- harness feedback, build-loop stall rule (dev-cycle step 7) with subagents waiting on background work (friction): loop-idle-on-monitor-reads-as-running: `SendMessage` queued until the next tool round and did not wake them. The two-hour rule stopped one, at about the moment it may have been waking; the other woke by itself and finished cleanly. Sepa... (signal: harness feedback philosophy-research F-012, docs/working/feedback/philosophy-research.md)
- harness feedback, build-loop stall rule (dev-cycle step 7) with background subagents (friction): subagent-tool-call-never-returns: each loop's transcript ended on a `tool_use` with no result (`Bash` 03:43, `Skill` 03:53, `Bash` 04:26 local). None woke by 06:28, although the orchestrator's own commands ran normally and the audi... (signal: harness feedback philosophy-research F-013, docs/working/feedback/philosophy-research.md)
- harness feedback, build-loop worktree lock with dev-cycle step 1's merged-branch cleanup (friction): locked-loop-worktree-blocks-branch-cleanup: the lock stays after the merge. `git branch -d` refuses each such branch ("checked out at"), so merged branches pile up until the owner runs a removal paste. That happened with Q-155 (39 branches) ... (signal: harness feedback philosophy-research F-014, docs/working/feedback/philosophy-research.md)
- harness feedback, dev-cycle Rules, "The orchestrator's git" identity check (friction): identity-check-misses-environment-identity: the skill says `git -C WT config user.email` and `user.name` "must each print one (none: a stop)". Both print nothing here, so the rule as written stops every iteration, although git would not make... (signal: harness feedback philosophy-research F-015, docs/working/feedback/philosophy-research.md)
- harness feedback, dev-cycle step 1, the health checkout HC (friction): health-checkout-has-no-build-cache: a fresh HC has no `.lake`, so the check would rebuild Mathlib and 304 modules from nothing. The iteration symlinked `.lake/packages` to the main checkout's and copied `.lake/build` and `.lake/confi... (signal: harness feedback philosophy-research F-016, docs/working/feedback/philosophy-research.md)
- harness feedback, `build-loop.sh --free-worktrees` in dev-cycle step 1 (works): free-worktrees-releases-finished-loops: `--free-worktrees` printed three `freed` lines, and `git branch -d` then deleted the three merged `lean/*-2026-11-07` branches. (signal: harness feedback philosophy-research F-017, docs/working/feedback/philosophy-research.md)
- harness feedback, dev-cycle step 0.3 (the iteration's worktree) and the stop rule (fails): no-worktree-sandbox-stops-cycle-unfiled: `git worktree add -b chore/dev-cycle-2026-11-13-0037 …` created the branch and then failed with `fatal: could not create directory of '/workspace/.git/worktrees/wt-dev-cycle-2026-11-13-0037': Read-... (signal: harness feedback philosophy-research F-018, docs/working/feedback/philosophy-research.md)
- harness feedback, dev-cycle Rules ("Its own directory and worktree") and step 10 (`build-loop.sh --start` worktrees) (friction): worktrees-under-dot-claude-prompt-on-every-write: the owner reported the session's permission asks as excessive and denied some (not because the actions were wrong) to keep a record. The denied call was the Write tool creating `/workspace/.claude/... (signal: harness feedback philosophy-research F-019, docs/working/feedback/philosophy-research.md)

## Brainstorm 2026-11-16 (iteration 2026-11-17-0012)

Trigger: 16 seeds since the last brainstorm, all from the philosophy-research harness-feedback ingest (7b0479ee, F-004 to F-019). Read against main at 7b0479ee: F-008 is fixed (the self-merge floor's record list, `scripts/lib/dev-cycle-read.sh:991`, no longer names `docs/thoughts/`), F-014 is fixed by `--free-worktrees` (F-017 confirms it), and F-015 is fixed (the identity check now asks `git var` with `user.useConfigOnly`). F-004 and F-005 are the Now follow-up `questions.sh record <answers-file>`.

- Let a build loop merge the default branch into its own branch: the dispatch prompt's "never … merge" (`scripts/build-loop.sh:1873`) forbids only merging into the default branch, matching the gate's own "merge the default branch into HEAD first" refusal (signal: philosophy-research F-009, two loops read it two ways on one day)
- A stop whose conflicting paths are all generated files (a repo setting lists them) goes back to its loop to merge the default branch in, with no owner entry, within the dispatch cap; three or more shapes (setting, regenerate at merge, no change), so flag for divergent design (signal: philosophy-research F-010; F-006's newer-rule refusal costs the same three answers)
- `workflows/parallel-worktrees.md` tells a subagent to return a report as text in its final message, and the parent writes and commits it, since Claude Code's Write tool refuses a subagent's report file (signal: philosophy-research F-011 and belegarth-herald F-010, the same refusal in two projects)
- Put the cycle's and the loops' worktrees and caches outside `.claude/`, or ship an allow rule scoped to them, and say in the skill that a brief write and the commands that depend on it go in separate responses; three or more shapes, so flag for divergent design (signal: philosophy-research F-019, about 18 brief writes prompting in one session and one half-landed iteration)
- A per-repo health-checkout preparation line in `docs/dev-cycle.md` (paths to link or copy from the main checkout), so a repo whose check needs a build cache does not rebuild it in every HC (signal: philosophy-research F-016, a Lean cache of 1.9 GB)
- Step 0 tests that a worktree can be made before anything else, and the skill names where a stop is filed when no worktree can exist (signal: philosophy-research F-018; log row 88 keeps worktrees as how agents work)
- A judgment entry's "Why it's yours" line quotes the constraint text it relies on (signal: philosophy-research F-007, an entry that cited H1 for a change H1 does not cover)
- Tell a loop to run a wait on a file or job in the foreground, not through Monitor (signal: philosophy-research F-012, loops told so finished in 30 to 60 minutes; F-013's hangs have no known cause)
- The live-verify hook ignores MERGE_HEAD, so a loop hand-resolving a merge of the default branch that brings in an enforcement-file change is asked for a trailer it cannot give (signal: the F-009 loop's pre-mortem item 5, marker a3ef5a38)

## Brainstorm 2026-11-18 (iteration 2026-11-19-0300)

Trigger: roadmap Now held one item ready for a brief (the Q-278 rewrite), and Now changed since 45409926. Signals read: the O20 and Q-278 reader-testing sessions merged by hand today (44000c6d, 386ccfa3, e387ec24..f4156dd0), the owner's audience profile `docs/audiences/owner.md` (ratified, Q-299 [2]), and the Q-278 misread.

- Reader-test a `you: judgment` entry against `docs/audiences/owner.md` before filing it, at the light tier, only when it reopens a hard constraint or follows an earlier misread of the same question; the owner profile now exists and Q-278 showed a misread no simulated reader caught (signal: findings.md C1, both simulated readers caught the script name, the owner did not)
- A filing check: an entry that names its subject once, and then uses a near-synonym for it three or more times, is flagged before it is filed (signal: the owner profile's decider note, "a name given once, inside a gloss, is missed when the rest of the entry uses a near-synonym")
- Hold further reader-testing and audience-profiles skill edits until a second real session, since every lesson in ded17c89 rests on one contaminated session (signal: ded17c89's own Confidence: medium note); do nothing until then
- Reader-test the weekly digest once against the owner profile, since it is the one page the owner is meant to read cold every week (signal: trials T11/T12 live in the weekly digest, Q-286, asked again after the 2026-11-20 edition)
- Build loops write commit messages only under their own scratchpad, never a shared `$TMPDIR` name (signal: reopen-040 loop's 3e177e46 took another session's stale `$TMPDIR/msg1` after its own write was denied)

## Brainstorm 2026-11-21 (iteration 2026-11-21-0815)

Trigger: roadmap Now holds no item ready for a brief (all three are held), and Now changed since 75e5b4f5. Signals read: today's eight merge entries and their loops' reports, the two refused approved merges of report-findings (Q-349, Q-361), and iteration 0749's third land.

- Split `scripts/board.sh` (513 lines) under the ~400-line cap of constraint S8, before its next feature (signal: the board-weekly loop's note, merged f68df711 under Q-364: it grew from 499 to 513)
- `--check` names a review brief that touches code and commits no rubric as a line the merge entry must quote, so the owner is not the first to notice (signal: Q-362, questions-check-section merged 40e34124 with rubric `none` though its loop reported two review rounds)
- An approved merge refused for the main checkout's state files one `you: terminal` entry naming the paths and the command that clears them, instead of a silent retry each iteration (signal: Q-361 [1], refused at 0749 for the owner's untracked `test/skills/fact-check/output/` reports; Q-349 was refused for the same files on 2026-11-20)
- Step 6's "git mv the brief" says to stage the brief after its `Applied:` edit, or to move it first and edit after (signal: iteration 2026-11-21-0749 needed a third land because `git mv` staged the brief without its seven `Applied:` lines)
- An approval carries to a new tip whose change against main is byte-identical to the approved tip's (a pure merge of main), so a send-back after an approved merge does not cost a second ask; flag for divergent design, since it touches what an answer approves (signal: Q-361 re-asked for 82c11016 after Q-349 [1] approved 0df118cd, with the loop reporting the delta unchanged)
- Do nothing about merge-entry volume today: the owner answered eight at once with one line (signal: "Q-357..364: [1]" in session; watch Q-262 already holds the reopen triggers)
- Gate 1a's guide paragraph should name the git environment variables si-commit drops (signal: the validation-gates loop's note at 59ffd11a, si-commit.sh:88)

## Brainstorm 2026-11-24 (iteration 2026-11-24-0805)

Trigger: roadmap Now holds no item ready for a new brief (confine-tests waits on watch Q-301, egress on watch Q-167, the board's units 2 and 3 on unit 1, whose brief the owner wrote), and Now changed since 6c719cdd (the owner's board item, effb8587). Signals read: effb8587, the held merges Q-361 and Q-369, and the image lag Q-367.

- A brief the owner writes by hand gets a line in `guides/` saying the next iteration picks it up (adds its In flight line and dispatches it), so an owner session knows it need not edit In flight itself (signal: effb8587 added `docs/working/briefs/2026-11-23-board-split.md` with a Now line and no In flight line; this iteration added it)
- Ask the owner once whether a docs-only hand commit on main should skip the next health run, now that it has cost two full runs (signal: effb8587 touched only `docs/` and forced a full run; the roadmap Idea "Skip the health rerun for docs-only `other` commits" already holds adb22f4d's)
- Do nothing about Q-368's hold today: its terminal entry already names the one `mv` that clears it (signal: report-findings refused for the same untracked folder since 2026-11-20)
- `answer` prints the paste line when it stops on an unexpected status 1 (signal: the answer-file loop's note at fcc19d63)

- Say whether generated output counts toward the unit size cap, and record the in-loop size re-check (signal: step 2 at iteration 2026-11-25-0947: the board split 7df8055c changed 928 lines outside `docs/` by pr-prep step 1a's count, with no `Size:` line, split or waiver, and four data-only units pass 800 on the literal count)
- A release paste for an install that re-blesses carries the ask for the bless's `Verified live:` and `Next:` lines that watch Q-167 (post-install host checks) closes on (signal: step 3 at iteration 2026-11-25-0947: the Q-367 release re-blessed and its paste carried no such ask, the third install to miss it)
- The watching file's index lists open watches apart from closed ones (signal: iteration 2026-11-25-0452 recorded 12 open watches where the file holds 13; its index mixes the 13 open rows with 5 closed ones)

## Brainstorm 2026-11-25 (iteration 2026-11-25-0947)

Trigger: roadmap Now holds no item ready for a new brief (confine-tests waits on watch Q-301), and the digest's Now line reads "changed since a1a960f7" (the board's units left Now and merged, so all three build-loop slots are free). Signals read: this iteration's health log (24 warnings), steps 2 to 4, the `8.` lines of `docs/working/cycles/cycle-2026-11-24.md` (queue 0/3 in 7 of 12 iterations), and the roadmap's Ideas (77 items).

- Audit the roadmap's 77 Ideas against today's code in one research-only loop: built, stale or open, and for the open ones the paths, size and whether the owner must decide; it ends with a proposed Next of at most four (signal: two of three Ideas sampled this iteration are already built, the rubric-selection flake at 8daaa173 and the `HISTFILE` unset in `test/scripts/build-loop-orchestrator.bats`, while the slots sat empty for "no other Now or Next item")
- A brief carries the "rides with" Ideas its paths touch (signal: two Ideas wait for "the next review unit that touches `guides/`", and 8d89a32b and 33abb585 both changed `guides/cross-project-board.md` on 2026-11-24 without them; no step attaches a rider to a brief)
- The record's `1.` line gives the health check's warning count (signal: test-strategy's 24 "harness changed since generation" warnings came back with 58efb632, and the full runs at iterations 2026-11-24-2032, 2107 and 2026-11-25-0452 recorded "passed" without them)
- Do nothing yet about `answer`'s missing paste line and the two `guides/` riders: each is a few lines, and a loop with its review costs far more than that, so they wait for the audit's ranking (signal: the roadmap Idea "Size a brief against what its review costs", three small units at 1.3M to 2.0M review tokens each)
- The landing step compares a count of distinct harness lines across the report stamps with main's, so a branch that brings back stamps written before a harness change is seen at merge time (signal: the re-stamp loop's note at d09d197f: such a branch merges cleanly and only warns, which is how 58efb632 brought 24 warnings back)
- The digest's owner-report pattern also matches an Idea that cites the owner's feedback note or "your answer" (signal: the Ideas audit, 61041892: the fact-check policy Idea rested on the owner's 2026-10-20 feedback and was never ranked, because the pattern near `scripts/dev-cycle.sh:532` looks for "owner report" and its listed variants)
- A merge entry says in one line how the unit was reviewed (the skill's passes, or one reviewer per pass), taken from its rubric (signal: the fact-check practice research, e80b11b7: nine of ten code merges were reviewed by one hand-briefed reviewer and their entries did not say so; done by hand from iteration 2026-11-25-1148, not yet in the skill)
- Build loops commit their fact-check report files again, or the rubric carries a fixed line of runs per pass (signal: the same research: loops stopped committing report files on 2026-11-19, since 1f244424 told review agents to report in their final message, so a later count has only each rubric's prose to go on)
- Two more guides get the pasted-examples rule: `guides/bare-host-hook-wiring.md` ("4. Verify") and `guides/claude-config-security-checkup.md` still misbehave when pasted whole into zsh, through comment lines with an apostrophe or a live `>` (signal: the guides loop's note at ab54f388)
- The guides' paste check becomes a committed test, so a later edit cannot put a note after a command again (signal: the same note: the check is a scratch script printed in `docs/working/research-2026-11-25-guides-pasted-examples.md`'s appendix; 19 of 41 blocks failed before the fix, 2 after)
- `cc-push --help` prints examples that end in a note (signal: the same note, `devcontainer-config/cc-push.sh:7-10`; belongs with the roadmap Idea on cc-push refusing a `#` word)
- The dev cycle's shared reader does not let a failed stderr filter set a script's exit status: `scrub_reexec` in `scripts/lib/dev-cycle-read.sh` (near line 145) pipes stderr through a filter, and under pipefail the filter's failure on an unwritable stderr can make `board.sh` exit 1 for an answer that is written (signal: the security pass of the board-answer loop's review, rated Medium and older than its branch, noted at 35a3cd54 with the fix `{ scrub || :; } >&2`; gate code, a review unit)
- A signal between the board moving a repo's main and noting that it did reports a written answer as not written (signal: the same loop's note at 35a3cd54; found by reading, not run)
- A small tested script lists commits that changed a gated sandbox file with no `Live-verified:` trailer, so a watch on the live-verify gap has a check (signal: the hook-test loop's note at 335ad5dd: a shell one-liner for it drew new faults in each of three review passes and was removed; needed only if the owner picks Q-379 [1])
- `test/hooks/log-usage.bats` lines 162 and 183 set `GIT_CEILING_DIRECTORIES` on the wrong side of a pipe, so the hook under test never gets it (signal: the same note; found by reading, older than that brief)
- The live-verify suite's wiring case skips when `hooks/wiring.json` is missing, against the repo's rule that a missing repo file is a failure, and the suite reads the caller's global git config (signal: the same note)

## Brainstorm 2026-11-25, second (iteration 2026-11-25-1405)

Trigger: 12 ideas seeded since the brainstorm at iteration 0947, over the 10 that bring one. Signals read: those 12 seeds (all from today's build loops' handoff notes), the digest's open routes (four `you: judgment` entries opened today: Q-376 to Q-379), and two free build-loop slots.

- Commit the guides' paste check as a test and fix the two guides it still fails, as one tests-and-guides unit (signal: the guides loop's notes at ab54f388: the check is a scratch script, 2 of 41 blocks still fail, and nothing stops a later edit from undoing 41b33eba; no owner attention, and the guides are read in every repo)
- Fix three hook tests that pass without testing what they claim, as one tests-only unit (signal: the hook-test loop's notes at 335ad5dd, read against the code here: `test/hooks/log-usage.bats` sets `GIT_CEILING_DIRECTORIES` for the wrong side of a pipe at lines 162 and 183, and `test/hooks/live-verify-gate.bats:275` skips when `hooks/wiring.json`, a repo file, is missing)
- Hold every seed that ends in a merge entry for the owner, or that depends on an answer still open, until the four entries opened today are answered: the shared reader's stderr filter (a review unit on gate code), the script for a live-verify watch (only under Q-379 [1]), and fact-check report files or a runs-per-pass line (depends on Q-377) (signal: the digest's `you: judgment=4`, all opened today; decision 040's trigger counts asks per cycle)
- Do nothing now about the stamps' harness-line count at landing, the digest's owner-report pattern, `cc-push --help`'s examples and the signal window in the board's answer: each is small and none recurred; they stay in Ideas (signal: one note each, from one loop each)
- The merge entry's line on how a unit was reviewed needs no item of its own: it is in the dev-cycle skill unit already In flight (signal: seed of iteration 1148; brief `docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md`, item 2)
- Move `pin_hermetic_git` from `test/hooks/hermetic-git.bash` to a shared `test/lib/` helper and use it in the suites that restate part of it inline (signal: the hook-tests loop's note at cbff2522: sixteen other test files do, and override-log row C16 of 2026-10-06 deferred the same move)
- Sweep the suites outside `test/hooks/` for the inherited-`GIT_DIR` fault (signal: the same note: before the pin, a run of the hook suites with an inherited `GIT_DIR` wrote 40 fixture commits into the repository it named; only `test/hooks/` was swept)
- Two failure-pattern candidates: a variable set before the left side of a pipe never reaches the right side; `GIT_CONFIG_GLOBAL=/dev/null` does not hide git's global ignore and attributes files (signal: the same note; `docs/failure-patterns.md` is the owner's record, so each needs a review unit)
- The live-verify hook's `-F` reader cuts a message-file path at its first blank and then refuses a commit whose message has the trailer (signal: the same note; it fails closed, and belongs with whatever follows Q-379)
- Nine live-verify cases still fail when the temp root's path holds a blank, through the fixture guard the hook-test unit added (signal: the same note; only the `-F` cases were in that brief)
- One more review pass over `test/guides-paste-check.bats` and `test/guides-paste-check.py` (signal: the paste-check loop's note at 5c9a51b4: its third and last pass found two behavioural faults, the fixes were tested but not reviewed, and each earlier pass had found faults in the fixes before it; about 0.6M tokens by its own passes)
- Units keep ending at the review cap with a last pass that was not clean (signal: three of the seven loops that handed off on 2026-11-25 with code or tests say so in their markers: the board-answer fix at 35a3cd54, the dev-cycle skill unit at d6a45169 and the paste check at 5c9a51b4; bears on Q-377)
- A brief the self-merge floor would let self-merge, but that the cycle writes as review, says why in one sentence holding the words `review by choice:` (signal: the asks rerun, 9a4e67d8: of five such merge entries in 2026-11-20 to 11-25, two had a stated reason, one rested on a mistaken belief, one on habit and one had none on record)
- Say in step 0.1 what the release entry does with changed paths under a directory the image does not carry, other than `docs/`: this iteration gave a count for 83 run-record files under `runs/` instead of listing each (signal: iteration 2026-11-26-1931 rewriting Q-374 after the measurement merge 19650997)
- Give an Idea whose reported friction was closed another way a word the digest reads as closed, short of "parked", which needs an owner answer: the digest's list of Ideas carrying reported friction names "Build-loop future directions" on every iteration though its own text says nothing is open (signal: iteration 2026-11-26-1931, step 6; philosophy-research F-008)
- The roadmap's Ideas preamble had drifted 100 lines below its heading as new Ideas were added above it; nothing checks that a section's first line stays under its heading (signal: iteration 2026-11-26-1931 moved it back by hand)

## Brainstorm 2026-11-26 (iteration 2026-11-26-2014)

Trigger: 11 ideas seeded since the second brainstorm of 2026-11-25, over the 10 that bring one. Signals read: those 11 seeds (eight from build loops' handoff notes of 2026-11-25, three from iteration 1931), the owner's four answers of 2026-11-25 and 2026-11-26 (Q-376, Q-377, Q-379, Q-384), and a full queue (three loops running, four Next items waiting for a slot). No idea source is listed in `docs/dev-cycle.md` beyond this log.

- One tests-only unit for git isolation in the test suites: move `pin_hermetic_git` to a shared `test/lib/` helper, sweep the suites outside `test/hooks/` for the inherited-`GIT_DIR` fault, and fix the nine live-verify cases that fail when the temp root's path holds a blank (signal: three seeds from the hook-tests loop's note at cbff2522; before the pin, a run with an inherited `GIT_DIR` wrote 40 fixture commits into the repository it named, and only `test/hooks/` was swept; tests only, so no owner attention)
- Three one-sentence riders for the next unit that changes `skills/dev-cycle/SKILL.md`: a brief written as review where the floor would allow self-merge says why in a sentence holding `review by choice:`; step 0.1 says the release entry counts, not lists, changed paths under a directory the image does not carry; step 6 says what to do with an Idea whose reported friction its own text calls closed (signal: one seed each, from the asks rerun 9a4e67d8 and iteration 1931; Next item 4 is such a unit)
- Read review convergence from the three loops now running before building anything: under the restored policy each rubric says how many fact-check runs each pass made and whether the last pass was clean, which is what decision 031's "fails to converge" trigger needs (signal: the seed that three of seven loops on 2026-11-25 ended at the review cap with a last pass that was not clean; that trigger has read "cannot tell" in four full passes)
- Do nothing about one more review pass over the guides' paste check: it merged on 2026-11-25, outside the twelve merges the Q-384 loops cover as the cycle read the answer, and the owner has that reading in front of them; it joins those loops only if they widen the scope (signal: the paste-check loop's note at 5c9a51b4; about 0.6M tokens)
- The live-verify hook's `-F` reader stays with the Idea "live-verify-gate: commits it does not see": it fails closed, and the owner chose to leave the hook as it is (signal: the hook-tests loop's note; Q-379 [1])
- Do nothing about the roadmap preamble that drifted (one occurrence, moved back by hand) or the two failure-pattern candidates (the library is the owner's record; they ride with the next review unit that adds an entry) (signal: one seed each)
- A failure-pattern candidate: a reader of code that recognises some spellings of what it looks for passes every spelling it does not know; it has to list what it allows and refuse the rest, and pin the code it does not read by digest (signal: the trailer-scan loop's marker at a74f63f0: three review passes each found a fault in the same few lines; `docs/failure-patterns.md` is the owner's record, so it rides with the next review unit that adds an entry)
- The board's answers-file reader ends a project's answers at any line the board itself prints that holds `==` (a path in a `feedback` or `weekly` line, say): narrow and loud, read from the code and not run (signal: iteration 2026-11-26-2143 reading the board loop's last fix commit 0a15ed00 for merge entry Q-386)
- A review agent ran a fixture with python3 inside a loop's worktree and left an ignored `__pycache__` directory there, which git did not show and the health check then failed on: tell review agents to run fixtures from a copy, or have the health check's fixture count pass over bytecode directories (signal: the report-fixtures loop's marker at 7ce4be16)
- A failure-pattern candidate: a wording list standing in for a failure signal the stage before it did not read (signal: the same marker; three review passes each found lines the list wrongly passed; `docs/failure-patterns.md` is the owner's record)
- A `merge=union` line in `.gitattributes` would not reach the gate's merges: the gate reads no checkout's attributes and refuses `.git*` paths, so the Idea the owner said yes to needs a gate-side design first (signal: iteration 2026-11-27-0018 reading `scripts/build-loop.sh` near line 1278 before briefing roadmap Next 3, step (c); the override-log conflict of 2026-11-26 between two approved branches)

## Brainstorm 2026-12-01 (iteration 2026-12-01-1858)

Trigger: roadmap Now held one item ready for a brief (the review-cap research) and Now changed since the last brainstorm. Signals read: this iteration's `--status` (two loops shown working five days after their session ended), the leftover worktrees in `worktree list`, the record file dates, the weekly digest gap (last 2026-11-20), the questions loop's marker (Q-389), and the model change step 4b recorded.

- Do nothing about loops left "working" when the session that dispatched them ends: step 10's `--prompt --steal` takes their lock once it is two hours old, which this iteration does for both (signal: `--status` read 71c91903 and 129b8036 as working, five days after dispatch)
- Do nothing about the weekly digest gap of 2026-11-20 to 2026-12-01: no cycle ran, so nothing was there to digest; this iteration writes the next one (signal: `docs/working/weekly/` on main)
- Do nothing new about a merge entry that carries a loop's tentative-pick question: the In flight brief on one decision per entry decides it (signal: Q-389 folds the loop's warn-or-refuse question into its merge options)
- Name a finished iteration's leftover worktrees at step 0.3 (signal: `wt-dev-cycle-2026-11-27-0025` and its health checkout still registered, at main, with no record block naming 0025) — to Ideas
- Say in the record template that a day's file holds iterations past UTC midnight (signal: `cycle-2026-11-26.md` holds blocks 2026-11-27-0012 and 0018) — to Ideas
- Cut model usage by cache lifetime: subagents write 5-minute caches, main sessions 1-hour; since 2026-11-19 expired 5-minute caches re-wrote about 12M tokens (about 3% of subagent cost at API ratios, mostly after 5-15 minute waits), while moving all subagents to 1-hour would add about 68M; cache reads (context size times calls, about 300M weighted for subagents) are the larger lever, so a docs-only research brief would split read cost by loop phase and check whether a per-agent cache lifetime is configurable, briefed only on the owner's word (signal: owner raised it in session 2026-12-01; a transcript tally that session, not committed)

## Brainstorm 2026-12-01 (iteration 2026-12-02-0003)

Trigger: roadmap Now holds no item ready for a brief (each is held by an open entry, a watch, a hand count or the code-review-every-pass branch) and Now changed since 265ded3d. Signals read: `--status` (one loop ready at a new tip, one left working by the ended session), the ended loop's transcript, the merge-tree checks between the ready branches, the shell-parking count, and watch Q-381's first reading.

- Do nothing new about the override-log conflict between Q-389's and Q-390's branches: the auto send-back handles the second merge, and roadmap Next 3 step (c) already holds the union-merge design (signal: `git merge-tree` of d396a36f and 2a70f7b0 conflicts only in `docs/reviews/override-log.md`)
- Do nothing new about an approval that does not carry to a new tip: Next 3 step (b) holds it (signal: Q-385 [1] approved e062a15b; the same branch is asked again in Q-390)
- Do nothing about the shell-parking rule beyond its Now item: four of four parked dispatches lost no call, and the rule rides with the next unit that changes the dev-cycle skill (signal: `grep -c` over the three 1858 loop transcripts)
- Record a loop's wait that outlived its own timeout: the one-decision-entries loop's `timeout 540` wait returned 4 hours later (19:43 to 23:45 UTC), most likely a suspended host, and nothing in the loop or the record shows such a gap; a step 7 note when a working loop's last tool result came far past its call's timeout would tell a stall from a sleep (signal: that loop's transcript, agent-aa5292e93f3c2c0ee) — to Ideas

## Brainstorm 2026-12-01 (iteration 2026-12-02-0149)

Trigger: roadmap Now holds one item ready for a brief (the stale Android probe records) and Now changed since 0f8dafd1. Signals read: the two approved merges and the conflict send-back, the blocked one-decision-entries loop (Q-391), the merged recovery research, and the fall-through at 0029 UTC.

- Do nothing beyond the In flight land unit about the main checkout: the research's Path A covers the 2026-12-02 case, and the residual (unattributable edits at a changed path) has its own optional question (signal: research 1205b9fa)
- Do nothing new about the override-log conflicts: a third pair of approved branches conflicted there (Q-389 after Q-390), and roadmap Next 3 step (c) already holds the gate-side union-merge design; this raises its rank, not a new item (signal: the `--merge --approved Q-389` refusal at 0130 UTC)
- Do nothing new about loops past the review cap: the In flight fix-discipline brief answers it, and Q-391 asks the one loop that went past (signal: the one-decision-entries loop's five passes)

## Brainstorm 2026-12-01 (iteration 2026-12-02-0626)

Trigger: roadmap Now holds at most one item ready for a brief (the Android probe comments) and Now changed since the last brainstorm. Signals read: the Q-391 answer and its reading by `--check-answer`, the 0546 iteration's brief move against a moved main, the merged land unit, and the health check's timing note in Q-396.

- A merge entry's answer note reaches the loop or the record: `--check-answer` reads "[1], with a change" as plain `keep` (signal: Q-391 read as `drop` at 0626)
- Move a brief merged in step 7 only after merging main into WT (signal: the 0546 merge of main refused over a staged `git mv`)
- Do nothing new about the `build-loop-dispatch.bats` timing failure: one failure in many runs, it passed alone and in a full rerun, and today's two health runs passed (signal: Q-396's health check note)

## Brainstorm 2026-12-02 (iteration 2026-12-02-0806)

Trigger: roadmap Now holds no item ready for a brief (every one waits on Q-398 to Q-401 or a watch) and Now changed since the last brainstorm. Signals read: the 0740 iteration, the union research and union build loops' reports, the auto-send-back loop's open A11 question.

- A script mode prints whether an iteration is light or full, from `--main-log` and the newest record, so step 0.5 is read rather than judged (signal: iteration 2026-12-02-0740 ran light though `--main-log` printed a `gate` line, 1212ceed)
- Review replicates keep scratch under the loop's scratchpad, not `/tmp` (signal: the union research loop's fact-check replicate left four `/tmp/sim.*` directories the loop could not remove)
- Do nothing new about `scripts/build-loop.sh`'s size (2960 lines, +74 in the union branch): S8 names only `cc-isolated.sh` and `install.sh` as no-growth files, and naming another is the owner's constraints call, not a roadmap item (signal: Q-402's size line)

- Decide whether the fix-drift lite check earns its place: over ten fix batches it reported near none of the 25 problems its diff held; a replay of the ten ranges (about 0.65-0.85M tokens) would settle it (signal: docs/working/research-2026-12-02-031-fix-drift-widen-or-accept.md, For the dev cycle)
- Stronger fix-drift detection (a bigger model, or one call per file), only after that replay shows a recall gain (S7) (signal: same research doc, candidate D)
- A self-merge brief that changes code lists its `docs/reviews/` rubric path on its Paths: line, so the review lands with it (signal: 2026-12-03 the re-ask scan fix merged with "rubric none" because its brief, written by the cycle, left the rubric path off Paths:)
- Ship the reader-test write check (snapshot hashing and run-folder removal) as one tested script under `scripts/` that reads `git ... -z` itself, folding in rubric items A35, C29 and C30 (signal: the reader-test loop's marker at 3b4eede0 and its research doc's "For the dev cycle", final review pass 6)

## Brainstorm 2026-12-03 (iteration 2026-12-03-2354)

Trigger: roadmap Now holds no item ready for a brief (both wait on watches Q-301 and Q-393) and Now changed since the last brainstorm. Signals read: the owner's Q-350 walkthrough answers (3ae0a052), the digest's roadmap section, `worktree list`, and `--settings`.

- Check the roadmap's Next cap (five) where it can break: an owner-answer commit took Next from three items to seven at once, and only the cycle's step 6 noticed (signal: 3ae0a052, digest 2026-12-03 section 5)
- Free a dev-cycle iteration's own worktrees once its branch has merged: the 2026-11-27-0025 iteration's worktree and health checkout are still registered a week later, and `--free-worktrees` covers only loops' worktrees (signal: `git worktree list` at iteration 2026-12-03-2354)
- Do nothing new about the hand merge of the Q-350 answers: it is the owner's own walkthrough answers, listed under other commits as the design says (signal: `--main-log` `other` 3ae0a052)
- Do nothing new about the `readers ignored` line `--settings` prints every iteration: deleting the two lines from `docs/dev-cycle.md` is the owner's edit, and the line already says so (signal: `--settings` at iteration 2026-12-03-2354)
- `test/scripts/board.bats` test 216 ("a symlink at W's .git, git dir, index or HEAD reflog refuses, and nothing lands through it") failed once in the 2026-12-07-0533 health check, case `index`: "a write landed outside"; it passed 3 of 3 alone at the same commit. Diagnose before calling it load: the check diffs `ls -lR` of `out/`, which shows minutes, so a lock file git creates and removes beside the symlinked index would change `out/`'s mtime and only show when the minute turns (signal: health check at d104700d, under two loops' critics).
- Move the release paste's git checks (main tip, gate code unchanged since M) into `devcontainer-config/install.sh` itself, so running the installer directly is as safe as the paste (signal: owner note on Q-426, `docs/human-author/answers-12-7-26.txt:11-12`: closing VS Code to install means they often run install.sh directly without the questions file open; "not a priority, just an observation")
- A filter defined only in the owner's global git config (plain `git lfs install`) is read by no gate call, since `git_harden` sets `GIT_CONFIG_GLOBAL=/dev/null`, so the gate's fast-forward into the main checkout writes lfs pointer files where the owner's own git writes content; pre-existing, "may deserve its own brief" (signal: residual 1 of `docs/working/research-2026-12-03-gate-pin-filter-drivers.md`, merged 999a9f3e on Q-430)

## Brainstorm 2026-12-09 (iteration 2026-12-09-0910)

Trigger: roadmap Now holds no item ready for a brief (Now 1 and 2 wait on watches Q-301 and Q-393, Now 3 on Q-429 and Q-440) and Now changed since the last brainstorm. Signals read: this cycle's digest, the owner's token brainstorm filed at f1def267, the health of the questions counter, `docs/dev-cycle.md` (no idea sources listed beyond the idea log). Kept short: the owner's binding budget this week is tokens, and their own brainstorm filed eight Ideas today.

- Do nothing new about token cost: the owner's eight token-saving Ideas, filed today in roadmap Ideas, are this brainstorm's answer, and adding more would spend the budget they protect (signal: f1def267)
- `questions.sh counts` voids the whole count when one archived entry's answer date is before its Opened date (Q-416, opened 2026-12-03 local, answered 2026-12-02), so this week's ask counter and watch Q-381's conditions 2 and 4 read nothing; skip and name such an entry instead (signal: the weekly digest's counts run, 2026-12-09)
- Do nothing new about free build-loop slots: all three are free, but every Now and Next item waits on a watch, an owner answer or a host run, and dispatching research to fill them spends tokens the owner is short of (signal: step 8, queue 0/3)
- Run the repo's shellcheck gate inside `--check`/`--merge` (or require the loop's last health-check exit in its marker), so an approved merge cannot land a red health check (signal: f32e3bff, approved on Q-441, landed SC2154 in `test/scripts/questions-counts.bats` and turned iteration 2026-12-09-1920's health check red)
- harness feedback, dev-cycle step 7 (approved merge, auto send-back) (friction): approved-merge-lost-on-send-back: an approved batch's later branches conflicted with the earlier ones, went back to their loops, and their new tips were asked again; the owner wants a batched approval to carry. Already watched as unit B, the approval carry (watch Q-413) (signal: harness feedback behemoth-arsenal F-003, docs/working/feedback/behemoth-arsenal.md)
- harness feedback, dev-cycle step 7 (`--merge --approved`) (friction): merge-option-with-follow-up-not-approval: a merge entry's "[2] merge, then a follow-up" was read as drop; the skill now fixes a merge entry's options ([1] merge, [2] drop, [3] changes needed, [4] merge with ALT), so check no repo's entries still offer such an option (signal: harness feedback behemoth-arsenal F-004, docs/working/feedback/behemoth-arsenal.md)
- harness feedback, dev-cycle step 7 (marking entries answered) (friction): answers-file-entries-left-open: entries the cycle acted on from a committed answers file stayed OPEN twice; briefed as research this iteration (signal: harness feedback behemoth-arsenal F-005 and F-006, docs/working/feedback/behemoth-arsenal.md)

## Brainstorm 2026-12-10 (iteration 2026-12-10-2059)

Trigger: roadmap Now holds one item ready for a brief (Now 3, the Q-429 remainder, briefed this iteration; Now 1 and 2 wait on watches Q-301 and Q-393) and Now changed since 16a6775f (Q-429 answered at a405d0f7). Signals read: `--main-log` from 4d7dacc0 (six hand commits), the image manifest, the open questions. Kept to three: the owner's binding budget this week is tokens.

- Name, in the final message, a `you: terminal` entry whose paste's own commit subject is already on main, so the owner answers it instead of it sitting open: Q-447's paste commits "docs(constraints): S3 reuse outranks S8 where they pull apart (Q-436 [1])", which is 97d22f96 on main, and the entry is still OPEN (signal: `--main-log` `other` 97d22f96)
- A committed execution-log probe under `docs/reviews/execution-logs/` wrote a stray `before.bats` into the host checkout through an unset `$S`, and another sourced an absolute `/workspace/...` path that fails off the sandbox; fact-check probes that are committed should create and `cd` into their temp dir in the same script and abort otherwise, as the repo's CLAUDE.md asks of probes (signal: 7d671ab9's commit body)
- Do nothing new about the release built from 97d22f96 rather than the paste's M (4d7dacc0): the paste's nine checks compare gate code and the installer with M's, which were unchanged, so the image holds main's gate code (signal: `/opt/claude-workflows/.manifest` commit=97d22f96, and `git diff --quiet` of GATE_CODE from it to main)
- Add the failure-pattern entry the Q-429 loop proposed but could not write (`docs/failure-patterns.md` is a truth file): an `ls -l` listing that differs with no write, because a file's mtime is in the future after the container's clock steps back (signal: "For the dev cycle" in `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md`, merged 7cbad4ec)
- Look for other checks that compare a time against "now" and can flake the same way when this container's clock steps back a few hundred ms (signal: the same section; board.bats failed 3 in 150 before the fix)
- Review follow-ups outside the Q-429 brief's paths: run the pin's second copy in `test/lib/build-loop-fixtures.bash` under the owner's global-hooksPath shape (rubric C2), and give board.bats one listing helper instead of six copies (C6) (signal: rubric `docs/reviews/code-review-rubric-2026-12-10-q429-flake-and-git-config-gaps.md`)
- Add a failure-pattern entry: turning errexit off around a function means auditing every unchecked redirect inside it (signal: the first-open-wiring loop's marker, red P3-R1 fixed in 0e48fbcd, merged 29eb7c4b)
- Rename the three Duet audit files under docs/working/feedback/ so their names hold no spaces, or the cycle's --check-path refuses them and steps 2 and 3 can read the audits only through the triage doc (signal: both subagents of iteration 2026-12-14-2339 skipped them as "not an allowed path form")
- Re-run the which-code-review Skill-tool probe (about $0.5) when the container's Claude Code version changes, since 2.1.346 already changed how name clashes resolve (signal: the "For the dev cycle" section of research-2026-12-15-which-code-review-runs, branch research/which-code-review-runs)
- Give the code-review critic reports (security-review-DATE.md and the others) per-review names, as Q-469's fix gives the fact-check reports (signal: fact-check report names loop, research doc 2026-12-15 "For the dev cycle" C2)
- Use a separator no branch slug can contain in per-review report names, so fix/foo-r1 and fix/foo's r1 replicate, or feat/x and feat-x, cannot collide (signal: rubric amber row A8 and finding C3 of the fact-check report names loop)
- Widen lite-review.py's accepted row shapes (`1)`, bold numbers, bullets, table rows), which it still neither parses nor counts (signal: Q-471's loop, research doc 2026-12-15-lite-review-unparsed-rows "For the dev cycle")
- Give the fix-drift replay's driver its repo and output paths as arguments and have it strip the session and credential fields itself, before any second replicate is run (signal: "For the dev cycle" of research-2026-12-15-fix-drift-replay, merged 6f152a30)
- Close the remaining quadratic growth of `FINDING_RE` in lite-review.py with a possessive quantifier or a growth-ratio test, since the grammar suite's 20 s bound at 8 kB would not catch it (signal: the performance review of the lite-review parser fix, "For the dev cycle" of research-2026-12-15-lite-review-unparsed-rows, merged 757c3a42)
- Offer the owner one-line addenda for decision-log row 37 (the headless-call flag rule does not list `--strict-mcp-config`) and row 92 (the replay kept the prompt and changed the model), since the log is the owner's file (signal: the "For the dev cycle" sections of both research docs merged at iteration 2026-12-15-0514)
- When a `you: terminal` entry's paste runs the installer, carry the watches' "At the next release" asks on it as step 0.1 does for the image-lag entry (signal: step 3's subagent at iteration 2026-12-15-0514 found Q-458's paste would re-bless without the asks of watches Q-167 and Q-393; added by hand this time)
- Drop the `r<N>` token filter from pr-prep 6a's skeleton script, a leftover of the retired loop's branch naming (signal: "For the dev cycle" of research-2026-12-14-dead-text-sweep, merged a8483c23)
- Pass `--end-of-options` before the `--range` value `scripts/lite-review.py` hands to `git diff`, so a range that starts with a dash cannot be read as an option (signal: "For the dev cycle" of research-2026-12-15-lite-review-pin-sonnet, branch feat/lite-review-pin-sonnet at cd2de018; older than that branch)
- Record which model answered each fix-drift call, since the new default id `claude-sonnet-5-5` carries no date and the review-fix loop passes no `--out` (signal: the same section; the loop's known limit on Q-473)
- Tie the model named in `scripts/lite-review.py`'s header and in `workflows/review-fix-loop.md` to `DEFAULT_MODEL` with a test, so prose and constant cannot drift apart again (signal: the same section)
- Say in constraint H1's interim exception, or decide against it, that in this repo the fix-drift check runs from the branch's own checkout (signal: the same section; the owner's file, so an entry only if it is taken up)
- `workflows/review-fix-loop.md` lines 170-171 say the devcontainer linker installs `lite-review.py`, when it only links to the image's copy (signal: the same section, and the pass-1 amber row on the rollback line)

## Brainstorm 2026-12-14 (iteration 2026-12-15-0630)

Trigger: 14 ideas seeded since the last brainstorm (2026-12-10), 19 with this iteration's five. Signals read: the seeds above, the three merges of iteration 2026-12-15-0514 and their "For the dev cycle" sections, the Sonnet-pin loop's report, the open merge entries (Q-463 to Q-469, Q-473) and watch Q-381's count of them. `docs/working/feature-ideas.md` (the listed idea source) has not changed since 2026-03-23 and added nothing. Kept to five, each a grouping of seeds or a cost seen today; no new direction.

- One hardening unit for `scripts/lite-review.py` once the Sonnet pin lands: the unread row shapes, the remaining quadratic growth in `FINDING_RE`, `--end-of-options` on its `git diff`, a record of which model answered, and a test that ties the prose to the constant (signal: five seeds from three loops' "For the dev cycle" sections, all in one file that Q-473's branch is changing)
- One unit for review-report names after the fact-check names fix merges: per-review names for the critic reports, and a separator no branch slug can contain (signal: two seeds from the fact-check report names loop, rubric row A8; waits on Q-469)
- Collect the dated notes loops propose for the owner's decision records into one terminal paste: three loops in two days proposed one-line addenda the cycle may not write (decision-log rows 37 and 92, decision 001 line 51), and each sits in a research doc the owner will not open (signal: the "For the dev cycle" sections merged at 6f152a30 and 757c3a42, Q-469's follow-up (a), and the Sonnet-pin loop's report)
- Let a full block whose trigger verdicts were taken on the commit after step 7's own merges count for step 0.5's light-pass test: iteration 2026-12-15-0630 is a full cycle only because `--main-log` lists the three `gate` lines the previous iteration made itself, an hour after that iteration decided all 33 triggers on main at 757c3a42 (signal: this iteration's step 0.5; the cost is four subagent runs that re-read an unchanged tree)
- Do nothing more about the asks load until the by-choice brief merges: watch Q-381 is near two of its bars (16 merge entries against 13 build-loop merges since 2026-12-09), and the In flight brief removes the label that made six of them (signal: step 3's reading at iteration 2026-12-15-0514; decision 040's fired trigger)
- A sent-back branch at its review cap costs the owner two more entries for code they already approved: a blocked entry on the cap, then a merge entry for the new tip; let the loop end ready with the cap question in its marker, or let the approval carry when the code diff is unchanged (signal: Q-479, brief 2026-12-15-no-workflow-baseline-arm, same patch id outside `docs/` after merging main; watch Q-413 counts the second half)
- Have `check_answer` give its own reading when an option is followed by other text, for every caller (signal: the git exec-state answer-filter loop's "For the dev cycle" list, ready at 235efefa, merge entry Q-483)
- Revisit the git exec-state scan's cost with a second cut (signal: rubric row C31 of `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md` on the answer-filter branch, the same loop's list)
- Add a line to `guides/test-hermeticity.md`: a teardown that deletes a temp dir a test may have `cd`ed into runs `cd /` first, because bats runs `rm` after teardown and in a Claude Code shell `rm` is a `/bin/sh` script that prints `sh: 0: getcwd() failed` from a deleted directory (signal: the getcwd loop's research doc, merged at dcb6239b, proposed the text; `guides/` was outside its paths)
- Have review-fix loops record each fix-drift "unverified claim" they look up, with its file:line and outcome, so row 77's class can be re-scored once 30 line-number claims exist (about 6 to 16 weeks); a `workflows/review-fix-loop.md` change, so a review brief (signal: the fix-drift scoring research merged at e49b9b69, option [3]; only 19 of 65 recorded rows had an outcome the cycle could count)
- Correct the constraint-S1 gloss at `docs/working/research-2026-11-26-egress-android-review-fix-loop.md:117`, which says S1 covers "concurrency between sessions and outside parties' text"; it does not (signal: the fix-drift scoring research, row H55-r4-4, a wrong claim no pass caught)
- Find out why the Edit-deny and getcwd loops record no fix-drift run although `workflows/review-fix-loop.md:125-128` says to run one after each fix batch, and make the step either run or say why it was skipped; without it, decision 031's T4 cannot be told (signal: step 2 of iteration 2026-12-15-2044, T4 cannot tell)
- Reword the comment at `test/scripts/dev-cycle.bats:962-963` ("no reader takes a range as an answer label"): since 24c3eef7 `--check-answer` takes a range line from an answers file, so it reads stale; the test (range text inside a questions-doc entry) still passes (signal: step 4 spot-check, iteration 2026-12-15-2156)
- Say in `workflows/review-fix-loop.md` what a loop does when `scripts/lite-review.py` exits non-zero: fall through to the full review pass, as constraint H2 says of a cost-saving pre-step (signal: rubric row C10 of the lite-review list-envelope loop, `docs/working/research-2026-12-15-lite-review-list-envelope.md` "For the dev cycle", merged 79c1c1b8)
- Require `is_error is False` in `scripts/lite-review.py:317`: a missing or null field reads as success (signal: step 4 spot-check of 79c1c1b8, iteration 2026-12-22-0014 UTC; folded into the roadmap's lite-review hardening Idea)

## Brainstorm 2026-12-21 (iteration 2026-12-22-0014 UTC)

Trigger: a week since the last brainstorm (2026-12-14). Signals read: the 10 seeds since then, this cycle's step 2, 3 and 4 reports, the last cycle record's queue line, the open entries, and Q-474's paste against the local Claude Code changelog. `docs/working/feature-ideas.md` (the listed idea source) has not changed since 2026-03-23 and added nothing. Four ideas, each on the roadmap; no new direction.

- Host probes test the Claude Code that is running, not the image's (signal: Q-474's paste ran 2.1.316 from the image; the changelog first names the key it tests at 2.1.328)
- Make a version re-probe a script with stored expected verdicts, not a build loop (signal: three re-runs in a week, 2.1.347, 2.1.348 and 2.1.354)
- Have `--status` print how many briefs fill the queue (signal: iteration 2026-12-16-0008 counted six waiting briefs as filling three slots and wrote none)
- Flag a review brief whose paths neither the floor nor a never glob refuses (signal: the guard and firewall briefs of 2026-12-15, held for review because of the kind of path)
- Decide whether a loop may skip the fix-drift check, and have it record the skip in its rubric (signal: the single-live-option loop ran no fix-drift check and recorded no reason, the probe re-run loop skipped it because its brief rules out live model calls, and decision 031's T4 cannot be decided from records without it)
- Cut the exit scan's walk of standard loop worktrees when the digest runs it (signal: the git exec-state loop measured 7 to 20 s per digest on this checkout, past the ~10 s revisit line in the override log; its rubric rows A7, A8 and C31)
- Give the critic skills' standalone runs per-review report names too, when their eval reports are next regenerated (signal: the critic-report-names loop left four skills' fixed default names, which can still collide outside code-review)
- Have the build-loop gate print a branch's changed code lines and flag a count over the unit cap when no waiver is cited (signal: the mod-check loop reviewed a 698-line unit without a split or a waiver, and only its hand-back said so; Q-501)

## Brainstorm 2026-12-22 (iteration 2026-12-23-0311 UTC)

Trigger: roadmap Now held one item ready for a brief and has changed since the last brainstorm. Signals read: the four seeds since 2026-12-21, today's six cycle blocks and three health runs, the four loops' hand-backs, the open entries. `docs/working/feature-ideas.md` (the listed idea source) has not changed since 2026-03-23 and added nothing. Three ideas; no new direction.

- Measure why a health run takes about 19 minutes beside running loops, then cut that cost without dropping a check for code changes; joins the Idea on docs-only merges and moves to Next 4 (signal: three full runs on 2026-12-22, one of them red from load alone, each holding a free slot)
- Put the waiting notes for decision records in front of the owner in one paste; already an Idea, given its fourth note (signal: decision 036's re-run drafted new trigger words the cycle may not write)
- Do nothing about the briefs that misstate a figure they quote (signal: the decision 036 brief read "1 of 43" as the count of commits touching both sides; the loop caught it, and it is the first seen)

## Brainstorm 2026-12-22, second (iteration 2026-12-23-0454 UTC)

Trigger: roadmap Now changed since today's earlier brainstorm and holds no item ready for a brief of its own (one is held by watches, one rides with the next review brief). Signals read: today's four health runs, the load measurement above on the roadmap's Next 4, the last three cycle blocks. `docs/working/feature-ideas.md` has not changed since 2026-03-23 and added nothing. Three ideas; no new direction, since Next holds two ready items.

- A red health check prints how loaded the machine was, inside this container and outside it (signal: two of four full runs on 2026-12-22 were red from load alone)
- The dispatch land refuses a brief with no `Dispatched:` line (signal: iteration 2026-12-23-0311 left it off, and the re-dispatch cap read 0)
- Do nothing about the write guard refusing a scratch copy of the whole repository (signal: a spot-check in iteration 2026-12-23-0359 was refused once; reading the code answered it, and a looser guard would cost more than it saves)
- Re-dispatch a loop that stopped only because a subagent hung, without an owner entry (signal: Q-427, answered [1], and Q-502, the same stop)
- A line that only looks like a range is a skip for an answered entry too (signal: the refused-range-line loop, review pass 1)
- Remove the stray `.apir5-probe*.sh` files from the repo root (signal: the same loop's report)
- The scrub test's 1200-line run asserts its output holds no control sequence (signal: the scrub-test-load-flake loop's review)

## Brainstorm 2026-12-22, third (iteration 2026-12-23-0709 UTC)

Trigger: roadmap Now changed since the last brainstorm and holds no item ready for a brief of its own, and one build slot is empty. Signals read: this cycle's digest, the roadmap's Ideas, today's stopped loop. `docs/working/feature-ideas.md` has not changed since 2026-03-23 and added nothing. Three ideas.

- Find out whether the sandbox's network proxy drops a live connection (signal: two lines new in this digest's reading of the proxy log, "Task was destroyed but it is pending!" on a connection handler)
- Take the owner's Idea of splitting the dev-cycle skill into a core and per-step files into Next (signal: the skill loads whole at every wakeup, and most of today's iterations were light passes that skip four of its steps)
- Do nothing yet about hung review subagents beyond the re-dispatch Idea (signal: Q-427 and Q-502; the proxy brief may find a cause first)
- A confirming review pass runs its critics even when its fact-check finds errors (signal: the fix-discipline-passes research, 4 of 50 loops)
- Make the two review-exit texts agree (signal: the same research, item 3; Q-504)
- Lint 8 files at a time in the health check (signal: the health-run-cost research, 16 s against 55 to 58 s)

## Brainstorm 2026-12-23 (iteration 2026-12-23-0846 UTC)

Trigger: roadmap Now changed since the last brainstorm and holds one item ready for a brief. Signals read: this cycle's digest, the stopped design loop, the transcripts of this session's subagents. `docs/working/feature-ideas.md` has not changed since 2026-03-23 and added nothing. Three ideas.

- Stop build loops hanging on an approval nobody sees (signal: 12 commands held 10 to 87 minutes on 2026-12-23 UTC, two loops lost; replaying them through the write guard gives "ask" for each)
- Name an agent that has waited over ten minutes on one tool call (signal: watch Q-346 met; the cycle listed those loops as running)
- Do nothing yet about the clock that steps every 30 seconds (signal: the health-run-cost research; the brief in flight lists which tests it can break first)

## Brainstorm 2026-12-23, second (iteration 2026-12-23-0938 UTC)

Trigger: roadmap Now changed since the last brainstorm and holds no item ready for a brief in this session. Signals read: the stopped guard loop, this session's subagent transcripts, the digest. Three ideas.

- Build briefs that need no web page say "fetch nothing" (signal: one session-wide mark held 13 commands and stopped three builds)
- The check for a waiting agent looks for any call with no result, not at the last line (signal: the loop in Q-506 misread a pending call as finished)
- Do nothing to fill the free slot: three finished units already wait for the owner's merge answer, and each review unit adds another (signal: Q-500, Q-501 and Q-503 open since 2026-12-22)
- The gate's review line says how many ambers it closed only on a revisit note, instead of "none open" (signal: Q-507's rubric has row A13 marked Open, and `--check` printed "0 red and 13 amber rows, none open")
- The runtime-log digest counts `Too many open files` lines on their own, not as a dead pinned address (signal: the held-relays research doc, "For the dev cycle" item 3; only worth it if that change merges)

## Brainstorm 2026-12-23, third (iteration 2026-12-23-1611 UTC)

Trigger: roadmap Now holds no item ready for a brief and has changed since the last brainstorm (its two ready items were briefed at iteration 2026-12-23-1536). Signals read: this session's agents and their session IDs, the two builds in progress, the open entries, the Ideas, the seeds below the last heading; the idea source in `docs/dev-cycle.md` was not re-read, since nothing has changed it today. Three ideas.

- Fill the free slot with the parallel lint, already in Ideas (signal: it is measured, needs no owner answer and merges itself; ten finished or stopped units and choices already wait for the owner)
- Say that `/clear` ends the write guard's web-fetch mark, and check it by the current session ID (signal: two builds held for "a new session" were released by the owner's `/clear`; the task folder still names the old, marked ID)
- Do nothing to add review units while the owner's queue is this long (signal: ten open judgment entries, the oldest from 2026-12-14)

## Brainstorm 2026-12-23, fourth (iteration 2026-12-23-1739 UTC)

Trigger: roadmap Now changed since the last brainstorm and holds no item ready for a brief (its one ready item was briefed at iteration 2026-12-23-1655). Signals read: this digest, the refused merge of Q-503, the full health check's warnings, the Ideas, the seeds below the last heading; the idea source in `docs/dev-cycle.md` (`docs/working/feature-ideas*.md`) has not changed since 2026-03-23 and added nothing. Three ideas.

- Compare the failure-pattern numbers of the branches waiting to merge before asking the owner (signal: Q-500 and Q-503 both took FP-214, so an approved merge was refused and asked again as Q-510)
- Clear or retire the three persona-age warnings in the health check (signal: printed on every run, 234 days against a limit of 180)
- Do nothing to add work now: all three slots are full, and the two items held for the owner need only Q-510 (signal: this digest's section 5)

## Brainstorm 2026-12-23, fifth (iteration 2026-12-23-1852 UTC)

Trigger: Now holds no item ready for a brief and has changed since the fourth, and one of three build slots is free. Read: this digest, the Ideas, the last three builds' "For the dev cycle" sections; the idea source in `docs/dev-cycle.md` has not changed since 2026-03-23. Three ideas.

- Close three small test gaps in one build: the in-loop deadline checks of the first-open check, the network profiles' comment lines, the scrub test's long line (signal: three finished builds each named one and none was large enough for a brief alone)
- Give each health run a view of only its own processes, or make every test that needs a real hidden process take a shared lock (signal: a build's reproduction of the T92 leak failed the cycle's own health check at 331c608e; the running fix may settle this, so nothing is filed yet)
- Do nothing about the persona-age warnings until a session with web access is free: re-sampling needs it, and builds share this session's web-fetch mark (signal: three warnings on every health run)

## Brainstorm 2026-12-23, sixth (iteration 2026-12-23-1947 UTC)

Trigger: Now holds no item ready for a brief and its text has changed since the fifth, and two of three build slots are free. Read: this digest, the Ideas, the two newest builds' "For the dev cycle" sections; the idea source in `docs/dev-cycle.md` has not changed since 2026-03-23. Three ideas.

- Close the places where the health check still stops or skips without a word, in one build (signal: the missing-tools build named four, and the parallel-lint build one)
- Refuse a test that hides a process from every reader (signal: T92 did, and other installer tests failed for it; only a comment in `test/install-host.bats` now says not to)
- Do nothing about `override-log-prefilter.py` missing from this container: the next release brings it (signal: a review build ran main's copy instead)

## Brainstorm 2026-12-23, seventh (iteration 2026-12-23-2200 UTC)

Trigger: Now holds no item ready for a brief and has changed since the sixth, and one of three build slots is free. Read: this digest, the Ideas, the two newest builds' "For the dev cycle" sections; the idea source in `docs/dev-cycle.md` was read for the earlier ones today.

- Print the machine's load beside a failed suite, and name three more skips, in one build (signal: two health checks failed from load alone on 2026-12-22, and the build merged at 693c714b named the skips)
- Have a build that gives the owner a measured figure say which sizes it measured (signal: Q-507's figure was too low, so Q-513 asks again)
- Share the retrying file listing between the health check and the test runner (signal: the build merged at 693c714b left two copies)
- Do nothing about the remaining small skips until one is seen (signal: no file triggers them today)
- The write guard reads a path ending in `node/... -c` as the command `node -c`, so an ordinary `head -c` counts as a write; tighten that pattern and bound its scan, as its own unit, since the hard rules share it (signal: 4 of the 23 prompts counted in docs/working/research-2026-12-23-loops-stuck-on-approval.md came from it)
- A shell write to `skills/x/SKILL.md` in a checkout gets no opinion from the write guard while an Edit of the same file asks; make the two agree (signal: the same research doc, "For the dev cycle")
- Have the merge gate print the commits made after a rubric's `Commit:` line, as one more advisory line, so the long git command can leave the dev-cycle skill (signal: the tech-debt review of the open-points line, docs/working/research-2026-12-22-merge-entry-open-points.md)

## Brainstorm 2026-12-23, eighth (iteration 2026-12-24-0536 UTC)

Trigger: Now holds one item ready for a brief and has changed since the seventh, and one of three build slots is free. Read: this digest, the Ideas, the three seeds since the seventh, the two newest builds' "For the dev cycle" sections; the idea source in `docs/dev-cycle.md` was read for the earlier ones today. Four ideas.

- Fix two write-guard misreadings in one build, after the build that edits that file has merged (signal: the two write-guard seeds above)
- Have the merge gate print the commits made after a rubric's stamp (signal: the seed above, and two iterations that typed the command by hand)
- Do nothing about the unprotected lines that call the mod check: the tests already fail when either call goes missing (signal: the mod-check build's "Still open" note)
- Do nothing more to fill slots: once the two merge questions are answered, the merges and the release bring the next work (signal: this digest's section 5)

## Brainstorm 2026-12-23, ninth (iteration 2026-12-24-0547 UTC)

Trigger: Now holds no item ready for a brief and has changed since the eighth, and one of three build slots is free. Read: this digest, the Ideas, the blocked template-trim build's marker and research doc; the idea source in `docs/dev-cycle.md` was read for the earlier ones today. Three ideas.

- Give a brief that asks for model runs a small budget for repeats on both texts (signal: Q-525, which one unexplained failed prompt caused)
- Do nothing to fill the free slot: three finished builds and a blocked one already wait for the owner, and the machine is busy (signal: a load average of 84 on 16 cores, and a build that gave up its full test run after 372 of 3,022 tests)
- Do nothing about that load here: no process in this sandbox was behind it when the cycle looked, so it came from elsewhere on the machine (signal: the process list at 2026-12-24T05:48Z)

- Say in subagent and build-loop briefs that a worker may report "this brief seems wrong" and stop, and give the why in short prompts too; the text is drafted in `brief-pushback.md` on branch `draft/harness-comfort` (aac00752), and the build-loop half changes gate code (signal: the owner's suggestions in session, 2026-12-25)

## Brainstorm 2026-12-25

Trigger: Now holds no item ready for a brief, it has changed since the last brainstorm, and all three build slots are free. Read: the digest, the seeds since, the drafts on branch `draft/harness-comfort`, the open watches. Four ideas; the first two are briefed in this iteration.

- Say in the sub-agent briefing guide that "this brief looks wrong" is an acceptable result (signal: the owner's suggestion in session, 2026-12-25)
- Let a build loop stop because its brief rests on something false, and have the cycle check that itself (signal: the same suggestion; the prompt's stop conditions leave it out)
- Free the worktrees that finished dev-cycle iterations of ended sessions left behind (signal: git refuses to delete the same merged branches in every full cycle, because a leftover worktree has them checked out)
- One script for the cycle's start sequence, which stops at the first failure (signal: a memory note about a failed worktree add that fell through to the main checkout, marked "keep until a check exists" in the drafts of 2026-12-25)

- End the build prompt's list of stop conditions with "or another stop this prompt names", since it leaves out a missing workflow file, a merge conflict and a long wait (signal: the wrong-brief build's notes for the cycle and the override log's row of 2026-12-24)

## Brainstorm 2026-12-25, second (iteration 2026-12-26-0146 UTC)

The day's second. Trigger: Now holds no item ready for a brief and has changed since the last brainstorm. Read: the digest, the one seed since, the Ideas with a signal that came back, the open watches. Three new ideas; two older Ideas go to a brief (the options-table warning and the version re-probe).

- A watch's reading replaces the last "not met" line (signal: the open watches are 89 KB, nearly all dated lines that say "Not met")
- Decide again only the revisit triggers whose inputs moved since the last full cycle (signal: two full cycles an hour apart wrote 33 verdicts each, none "fired")
- Start the health check after approved merges, not before (signal: Q-548 has to call the newest merge unchecked)
- Say "stop processes by PID, never by name" in the briefs the code-review skill gives its critics (signal: a fact-checker's clean-up on the version-check build killed processes by a broad match, very probably another reviewer's test run)
- Let the health check pick its job count from free memory as well as cores (signal: 2026-12-26 a run was stopped for low memory, so the next ones were set to 4 jobs by hand, and on 2026-12-29 that was needlessly slow on an idle machine)
- A build loop has its last fixes read before it marks its branch ready (signal: 8 of the first 10 "Open points" lines say that no review pass read the last fix, watch Q-519)
- The script behind watch Q-530 says how many summaries it saw when it cannot tell (signal: its first reading on 2026-12-29 gave a reason but no count)
- Print the "shared harness changed since generation" warning once per run, with the number of old stamps and their hashes, in place of once per test (signal: the third clean-up of these warnings in six weeks, 643 lines this time; `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md`, "For the dev cycle")
- The test that no host-only tool is copied into the image also reads `ADD`, later sources and odd spellings of `COPY` (signal: row C3 of `docs/reviews/code-review-rubric-2026-12-29-no-early-exit-pipes-in-tests.md`; today's Dockerfile has no such line)

## Brainstorm 2026-12-29 (iteration 2026-12-30-0443 UTC)

Trigger: the owner asked in session. Now holds no ready item, two of four build slots are free, and six ideas were seeded since the last brainstorm. Read: the digest, the six seeds, the Ideas, the owner's direction note of 2026-12-28 as changed on 2026-12-29, today's builds' "For the dev cycle" sections, and their token use split by agent. The idea source in `docs/dev-cycle.md` has not changed since 2026-03-23 and was not read again. Seven ideas kept, the first briefed in this iteration.

- Count what the second and third fact-checks of a confirming pass find (signal: fact-checks used 16.62M of the 43.78M weighted tokens of the seven builds that finished on 2026-12-29, and decision-log row 63's own test was never counted)
- A brief that rests on "X failed" quotes the evidence for it (signal: Q-568, a build approved on a failure that did not happen)
- The go question gives the range of all finished builds (signal: small builds used 1.82M to 10.18M, large ones 6.44M and 9.83M)
- A build's last fixes get a read before it says it is ready (signal: the seed above; more than three ways, so divergent design first)
- Print the old-stamp warning once per run (signal: the seed above)
- Reviewers stop their processes by number, never by name (signal: the seed above)
- The health check picks its job count from free memory too (signal: the seed above)
- Joined to an older Idea: one script for the cycle's start, which also says light or full (signal: a session of 26 iterations wrote it by hand)
- Weighed and left out: passes that find nothing to do write no record (signal: only 3 of the 26 iterations of 2026-12-29 were of that kind)
- Weighed and left out: the script of watch Q-530 says how many summaries it saw (signal: the seed above; it lists them since the readings of 2026-12-30 UTC)
- Weighed and left out: the image test also reads `ADD` and odd spellings of `COPY` (signal: the seed above; the Dockerfile has no such line)
- Do nothing to fill the fourth slot: the other ideas worth a build change the dev-cycle skill, which the running later-no build is changing (signal: that build's brief)
