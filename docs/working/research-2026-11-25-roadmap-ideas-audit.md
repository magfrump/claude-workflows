# Research: the roadmap's Ideas, audited against today's code

- **Goal**: Say for every item under `## Ideas` in `docs/roadmap.md` whether it is already built, stale or still open, with evidence, and give the dev cycle four short lists it can apply without asking.
- **Problem framing**: Ideas has grown to 80 lines that no step re-reads, so finished and overtaken items hide the few worth building while build-loop slots sit empty. Considered and discarded: "the cycle lacks ideas and needs a better brainstorm" (the slots were empty for want of a *ready* item, and this audit finds ready ones already in the list).
- **Project state**: this branch delivers one research doc and no other change · standalone, feeding the dev cycle's roadmap step · not blocked (cite: `docs/working/briefs/2026-11-25-roadmap-ideas-audit.md`)
- **Task status**: complete (research written; one review round and a confirming pass, their findings fixed; the dev cycle applies the lists in the last section)

Brief: `docs/working/briefs/2026-11-25-roadmap-ideas-audit.md`. Branch: `docs/roadmap-ideas-audit`. Date: 2026-11-25. Scope: research only. This doc is the whole output: no code, test, skill, workflow, instruction file or roadmap line changes.

## Summary

The Ideas list was taken from commit b54d9d30 (main's tip when this loop was dispatched; `docs/roadmap.md` lines 65 to 413). It holds 80 top-level items there. The brief says 77 because the same cycle iteration that proposed this audit then added three (items 1 to 3 below).

| Verdict | Count | Items |
|---|---|---|
| Built | 7 | 20, 29, 34, 38, 66, 72, 75 |
| Stale | 12 | 15, 18, 19, 27, 32, 36, 40, 41, 67, 73, 76, 80 |
| Parked or dropped, as it says | 3 | 11, 12, 39 |
| Not an idea (a running log) | 2 | 13, 60 |
| Cannot tell | 1 | 14 |
| Open | 55 | the rest; 42 repeats 28, and one half of 35 and of 56 is built |

So 19 of 80 lines (24%) leave Ideas as built or stale. Two more go by folding (item 42 into 28, item 60 into 13) and one one-line Idea is added, which leaves 60. Of the 55 open items, 26 need no owner call before a build and 29 wait on a call, or on a fact only the owner has. Most of the 26 are a few lines each. The honest reading is that few Ideas are worth a unit on their own. I propose four pieces of work for the roadmap's Next section. Together they cover 9 of the 26 Ideas, or 12 if three one-sentence fixes to the same file are added to the fourth.

Two things turned up beyond bookkeeping:

- Item 44 ("Check that code review follows decision 031's k policy", that is, how many fact-check runs each review pass makes) rests on the owner's own feedback note of 2026-10-20. The dev cycle moves an Idea that carries an owner report out of Ideas by rule, but its digest looks for the words "owner report" and this line says "the user's feedback", so that rule (in place since 2026-11-19) has not picked it up. It is proposed as Next 2.
- Item 58 already says the hook that asks for a `Live-verified:` trailer misses a `git -C DIR commit`. The hook has the same gap for the form every build loop is told to use, `cd WORKTREE && git commit`: the hook reads the staged files of the directory it runs in, not the commit's. No harm is on record (the reviewer found every commit to a boundary file since 2026-10-17 carries its trailer), and the roadmap line notes each case is still caught later, at the host's re-bless. It is the next best candidate after the four proposed.

## How the audit was done

- I read `docs/roadmap.md` whole at b54d9d30, `docs/constraints.md`, `docs/dev-cycle.md` and step 6 of `skills/dev-cycle/SKILL.md`.
- Four read-only research subagents each took a slice of the list (items 1 to 21, 22 to 45, 46 to 60, 61 to 80) and checked each item against the code, the decision log and the questions archive with `git`, `rg` and file reads.
- I then re-read the evidence myself for every verdict that would move or delete a roadmap line: all 7 built, all 12 stale, the 3 parked or dropped, and the 2 logs. For open items I spot-checked the line citations of the ones proposed for Next. Evidence in open rows that I did not re-read is tagged [reported].
- Evidence came from `git`, `rg` and file reads only (with `sed` and `awk` to print line ranges, and a short script to recount this doc's own table). No repo script, hook or test was run; no verdict needed one. Every "built" below is a commit on this branch's history and a code or doc line, not a test run.
- The "Files read" list at the end holds every file the author or a subagent read.
- Tags: [observed] means I read it directly; [reported] means a subagent or the reviewer read it and I did not re-read it; [inferred] means derived from what was read; where none holds the row says what would tell.

## What exists

- **The list.** `docs/roadmap.md` lines 65 to 413: 80 `- **…**` items, with one line of prose in the middle ("Unranked. Each names the signal that motivates it.", line 173).
- **What already moves an Idea.** Step 6 of the dev-cycle skill (`skills/dev-cycle/SKILL.md:716-728`) moves an Idea to Now only when it names a harness-feedback entry or an owner report; the digest finds those by pattern (`scripts/dev-cycle.sh:518-535`). Every other Idea waits until someone picks it. Nothing re-reads Ideas for staleness.
- **What already expires a rider.** Step 8 (`skills/dev-cycle/SKILL.md:911-913`) lets a Now or Next item that "rides with" another unit go alone after two cycle records. It does not read Ideas, so an Idea's rider never expires (item 1).
- **The self-merge floor.** A build loop's change lands without the owner unless a path is on the floor: instruction files and `SKILL.md` files, dot paths, the gate's own code (`scripts/build-loop.sh`, `d6.sh`, `dev-cycle.sh`, `questions.sh`, everything under `scripts/lib/` and `skills/dev-cycle/`; `GATE_CODE` at `scripts/lib/dev-cycle-read.sh:1052`), truth files (`docs/constraints.md`, `docs/dev-cycle.md`, `docs/decisions/`, `docs/human-author/`, `docs/failure-patterns.md`; `truthrule`, line 998), the cycle's own files, and everything under `workflows/` (the "never" line in `docs/dev-cycle.md`). The route column below uses this.
- **Host steps.** A commit touching a sandbox-boundary file under `devcontainer-config/` needs a `Live-verified:` trailer, and one touching a host-only tool (`cc-push.sh`, `cc-verify.sh`, `cc-gitdir.sh`, `cc-exit-scan.sh`) needs `Host-tool-tested:` (`hooks/live-verify-gate.sh:83,91`). Step 8 briefs the code and files the host run as one terminal entry after the merge.

## Invariants

- This loop changes no roadmap line, question, watch, brief (beyond its own Status line) or code. [observed: `git diff --stat b54d9d30..HEAD` lists only this doc; the loop's last commit adds the brief's Status line, and nothing else]
- A parked or dropped Idea stays as it is: the roadmap grammar keeps it in Ideas with the owner answer behind it (`skills/dev-cycle/SKILL.md:690-694`).
- The roadmap's preamble and `## ` headings never change, and a brief a line names stays named (`skills/dev-cycle/SKILL.md:737-740`); the lists at the end move or delete Ideas lines only.
- Re-ranking that would reorder the owner's stated priorities is asked, not done (`skills/dev-cycle/SKILL.md:734-735`). The proposed Next below sits under the owner's one existing Next item and reorders nothing.

## Prior art

- Three earlier research-only loops produced one doc ending in "For the dev cycle" that the cycle applied: the harness-feedback triage (aa91635c), the herald friction triage (8ffddfaf) and the reopen of decision 040 (c3698169). This doc follows their shape.
- The cycle bundled small same-file skill fixes into one review unit once before ("Three dev-cycle skill fixes", 1f14e270). Next 4 below reuses that pattern.

## Gotchas

- Failure-pattern grep: FP-089, FP-153, FP-176, FP-184 (see Prior failures)
- The grep was `grep -inE 'roadmap|brainstorm|counts-written|count-claims|recollection' docs/failure-patterns.md`.
- Line 171 of the roadmap ("2026-11-21 (iteration 2026-11-21-0815): step 4b fired on 3422221b …") sits under item 21 but belongs to item 13, the deep-audit log. Commit 6c719cdd appended it at the end of the list instead of under its item.
- Item 12 (parked) says it comes back "only if watch Q-276 fires". That watch closed as met (`docs/working/watching.md:218-227`): the question went back to the owner as Q-278, which was then withdrawn unanswered, so the owner never refused anything. The question now waits behind the open watch Q-301 (which returns the test-confinement script's run-or-refuse question to the owner once an answer could change what the script does).
- Roadmap line numbers in this doc are b54d9d30's. While the audit ran, main moved one In flight line to Done (the test-strategy re-stamp, merged fb75ff9e), so at main's tip 90b9130e every Ideas line number cited here is one lower (the stray line 171 is 170, and so on); the Done line numbers cited are unchanged. No Idea's text changed.
- A Done line is a pointer, not proof. Two items the Done section seems to cover are only partly built (35, 56), and three built items have no Done line (38, 72, 75).
- The floor allows `guides/` to self-merge, but the cycle briefed the last guide edit as a review unit (`docs/working/briefs/closed/2026-11-23-validation-gates-literal-pathspecs.md:27`). The brief does not say why. The cycle picks the policy when it writes a brief.

### Prior failures

- FP-153 (counts written from recollection, not command output) and FP-089 (count claims drifting across documents): the counts in this doc come from the table below, recounted by script from its verdict cells before each commit. The first draft's Summary still carried one count written from memory (21 lines leaving, for 19), which the review caught.
- FP-176 (the brainstorm trigger counted the brainstorm's own output): the three Ideas added by the iteration that proposed this audit are audited like the rest, not skipped, so the list is the base commit's and not the brief's.
- FP-184 (a held roadmap item printed as unheld because one file was missing): for each "waits on" or "parked" item I read the questions archive *and* the watching file, since a hold can live in either.

## Verdicts, one row per Idea

In the roadmap's order. "Q-NNN" is an entry in `docs/working/questions-archive.md` (answered) or `docs/working/watching.md` (a watch) unless the row says otherwise; each is glossed where it first matters. Commit hashes are on this branch's history. "The skill" means `skills/dev-cycle/SKILL.md`.

| # | Idea (shortened) | Verdict | Evidence |
|---|---|---|---|
| 1 | A brief carries the "rides with" Ideas its paths touch | open | [observed] Step 8's rider expiry (`SKILL.md:911-913`) covers Now and Next items only. Five merges touched `guides/` on 2026-11-24, and two of them came from briefs written after both guide riders (items 4, 5) were on the roadmap (8d89a32b and 33abb585, briefed in 7b70e8ea at 12:44 that day); neither carried a rider. |
| 2 | The cycle record's `1.` line gives the health check's warning count | open | [observed] The record template line (`SKILL.md:995`) has no warning field. The 24 warnings themselves were fixed separately (fb75ff9e, merged after this audit's base). |
| 3 | Say whether generated output counts toward the unit size cap, and record the in-loop size re-check | open (smaller form) | The "record the re-check" half is already written (`workflows/review-fix-loop.md:59`, a `Size:` line in the commit body; reported) and was simply not followed. What remains is one sentence in `workflows/pr-prep.md` step 1a on generated and data-only output. |
| 4 | Say in `guides/` that the cycle picks up a brief the owner writes by hand | open | [reported] `rg 'briefs/' guides/*.md` prints nothing. The behaviour is real (`SKILL.md:674-675`). |
| 5 | The validation-gates guide names the git environment variables the commit helper drops | open | [observed] `scripts/lib/si-commit.sh:88` drops `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY` and `GIT_ALTERNATE_OBJECT_DIRECTORIES`; the "Who commits" paragraph (`guides/validation-gates.md:33`) does not say so. |
| 6 | The board's `answer` prints the paste line when it stops on an unexpected status 1 | open | [observed] `run_answer` (`scripts/lib/board-answer.sh:176-187`) prints its "not written" text only for a status above 1; a status-1 stop from a failed `cd` or `mkdir` returns silently. |
| 7 | `--check` flags a code-touching review brief with no committed rubric | open (smaller form) | `--check` already prints an advisory `rubric none:` line (`scripts/build-loop.sh:488-489`, since bb0030a1; reported). Missing: the merge entry the owner reads does not say so in plain words. It recurred in three later entries (archive lines 10241, 10283, 10455; reported). |
| 8 | An approved merge refused for the main checkout's state files one terminal entry | open | [observed] The rule is unchanged (`SKILL.md:879-882`: retried next iteration, named in the final message). The one case was handled by hand after two days of quiet retries (Q-368, a terminal entry asking the owner to move untracked report files). |
| 9 | Step 6 stages a closed brief after its `Applied:` edit | open | [reported] `SKILL.md:683-685` and `:888-891` say nothing about order; one extra land on record (cycle record of 2026-11-20, line 2082). |
| 10 | An approval carries to a new tip whose change against main is unchanged | open | [reported] The gate still pins the exact tip (`scripts/build-loop.sh:504-519`). The Idea itself says it needs a design pass and the owner's call. |
| 11 | Gate-only changes approved by the release paste | parked, as it says | [observed] `questions-archive.md:8823` "Q-323: [2]" (keep one entry per gate merge). The watch that brings it back, Q-262 (merge-approval revisit), is open (`watching.md:71-72`). |
| 12 | Models answer their own questions from the repo's docs | parked, as it says | [observed] `questions-archive.md:6514` "Q-274: [1] … Build nothing". Its "brings it back" pointer is out of date (see Gotchas): the live watch is Q-301, not Q-276. |
| 13 | The next deep audit's sample | not an idea | It is the running log that step 4b of the skill (the deep-audit check, `SKILL.md:605-624`) appends to: 14 dated "step 4b fired" lines since 2026-11-13 (13 under the item, out of date order, and the stray line 171). No audit is asked for; the owner starts one. |
| 14 | Record out-of-cycle session answers through `--answered` | cannot tell | [reported] Not built, and the Idea names no concrete change: any commit that is not a cycle land makes the next iteration a full one (`SKILL.md:395-397`), so re-classing the commit would not remove the cost it names. What would tell: whether the owner minds one health run after an answer committed by hand, and how many iterations since 2026-11-20 were full only for that reason. Two newer routes (answers files, 3422221b; the board's `answer`) already avoid the hand merge. |
| 15 | Say what "a cycle" is in decision 040's ask-count trigger | stale | [observed] Asked and answered: `questions-archive.md:8973` "Q-341: [1]" (reopen the decision). The reopen merged as c3698169 with "no change", and the open watch Q-355 (`watching.md:176-184`) now holds the per-day reading. The decision record's own sentence (`docs/decisions/040-questions-doc-owner-only.md:96`, "per cycle") was left as it is. |
| 16 | Align the record template's `8.` line with step 8's new rule | open | [observed] The template (`SKILL.md:1003`) still reads "why each free slot stayed free"; step 8 (`:916-919`) asks for each held item and its hold. It waited on the merge that changed step 8 (approved as Q-289), which came on 2026-11-13 (f1238bdb). |
| 17 | The board treats a repo with no `docs/working/` as not tracked | open (held by its own clause) | [reported] Unchanged (`scripts/lib/board-collect.sh:48`). The Idea says build only if a second such repo appears; none is on record, and only the owner's host registry would show one. |
| 18 | A sandboxed worktree line in the live check | stale | [observed] Decision-log row 88 (`docs/decisions/log.md:111`, 2026-11-12): the Bash sandbox is not pursued, so the live check this line would join checks something main no longer has. |
| 19 | Brief the sandbox gaps' research now | stale | [observed] The research was briefed and merged the same day (d6b9206e), and row 88 then closed the subject. |
| 20 | Give the D12 doc item a deadline to brief alone | built | [observed] The "D12 doc item" was a decision-log row recording a change to decision D12 of the build-loop plan (the cycle runs as a loop); it waited to ride with a review unit. The row merged in the small-records unit (00e2e663), and the deadline became a general rule in f1238bdb (`SKILL.md:911-913`). The Done section already records both merges (roadmap lines 699-705). |
| 21 | Keep a release entry's live-check history in a linked working doc | open (smaller form) | [reported] The exact signal is gone (release entries carry no live-check history now). The wider problem, a terminal entry grown by dated appends, is the worst misreading named in the owner profile (`docs/audiences/owner.md:187`); no recurrence since 2026-11-18. Smaller form: one sentence. |
| 22 | Repeat the self-answer measurement in another repo | open | [observed] The owner's own note on Q-274 suggests it. It needs a session in another repo; nothing in this repo changes. |
| 23 | `scripts/run-tests.sh` runs the confinement probe and confines itself | open (held) | [reported] Not built. A new caller of `scripts/confine-tests.sh` is condition (c) of the open watch Q-301 (`watching.md:87`), which returns the run-or-refuse question to the owner; in this image the probe finds no tool, so the change would ship inert. |
| 24 | A Landlock tier in `scripts/confine-tests.sh` | open | [reported] Not built. It needs an amendment to decision 017 (test hermeticity), and a working tier would also fire watch Q-301. |
| 25 | Give a decision's runtime-log trigger a readable route | open (smaller form) | [reported] The paste alternative ran once (Q-255, a host check of the egress proxy's log, answered with 0 failures, `questions-archive.md:8750`), but the cycle is back to "cannot tell" (`docs/working/cycles/cycle-2026-11-25.md:38`). |
| 26 | Things waiting for a release need a list of their own | open | [reported] Step 0.1 rewrites the release entry whole each iteration with no slot for riders (`SKILL.md:268-271`, observed). It recurred on 2026-11-24: the release asked for in Q-367 (the entry before today's open release entry) ran without the pasted lines a watch was waiting for (`cycle-2026-11-24.md:400`). |
| 27 | A trial needs a closing step | stale | [observed] The second trial set was closed by two end-of-set entries (`questions-archive.md:7217` Q-286, which extended it a week, and `:8847` Q-327, where the owner named the three trials to keep), and `docs/working/trials/2026-11-06-attention-and-trust.md:32` records that no trial is running. As with item 32, the capability was never written; only the instance ended. If a third set starts, one line in its trial doc naming its end date and closing entry covers it. |
| 28 | Skip the health rerun for docs-only `other` commits | open | [reported] Step 1 skips only when every commit since the last run is a cycle land (`SKILL.md:418-421`). |
| 29 | Keep a loop's tests from writing the sandbox's shell history | built | [observed] 43bad29b put `env -u HISTFILE` on the one test that starts an interactive shell (`test/scripts/build-loop-orchestrator.bats:610-611`); `rg` finds no other interactive shell under `test/`. A general guard in `scripts/run-tests.sh` would be belt and braces, not needed. |
| 30 | One more read when a review loop's last round changed gate code | open | [reported] `workflows/review-fix-loop.md:24-49` has no rule for a fix made after the last review. The Idea asks for a divergent-design pass. |
| 31 | Size a brief against what its review costs | open | [reported] Step 8 has no sizing rule. The question it fed (Q-270, the light pass) was answered and built without it. The token study backs the signal (`docs/working/research-2026-11-11-cycle-token-cost.md:248-250`). |
| 32 | A brief quotes a hard constraint whole | stale (least sure of the twelve) | [observed] Its one signal, Q-272 (run or refuse when the test-confinement script has only its weak tool), went to the owner inside Q-274 (how far the self-answering plan goes) as a stronger rule ("a brief may not put a hard constraint's requirement out of scope", option [2]) and the owner chose [1], build nothing. The closed watch Q-275 dropped the rule for want of a confirmed case (`watching.md:231`). The dispatch prompt already quotes `docs/constraints.md` whole (`scripts/build-loop.sh:2153`). What would revive it: the owner refusing the exception when watch Q-301 returns the question. |
| 33 | The batch-routing reminder fires on a subagent's hand-back | open | [reported] The hook's header says it fires on every prompt by intent and asks for a new decision before narrowing; `docs/reviews/override-log.md:109` records "Won't-Fix (intended)". |
| 34 | `test/rubric-selection.bats` looks load-sensitive | built | [observed] 8daaa173; `scripts/self-improvement.sh:394-399` carries the fix and its reason. |
| 35 | Say what a fallback wakeup does, and keep corrected trigger evidence | open (smaller form) | The trigger half is built (804bb02e, `SKILL.md:1020-1021`: one verdict per trigger per full cycle; reported). The wakeup sentence is not (`SKILL.md:1148-1149`). |
| 36 | Retarget the deferred review re-evaluation at the model now in use | stale | [observed] Both texts it wanted changed are gone: the Next item it names is Done (358c2332) and watch Q-067 closed (`watching.md:198-200`). The deferred re-evaluation survives only in item 44's last sentence. |
| 37 | Give the skill a portable way to pass a list of names to a check | open | [reported] No such clause in the skill; sessions here still run zsh. |
| 38 | Move finished history out of Now | built | [observed] b7ebe774 added step 6's rule that every iteration moves a finished Now or Next item to Done (`SKILL.md:698-703`). Now holds one item today against nine in the signal. |
| 39 | Dropped 2026-10-30: the remote-name parsing branch | dropped, as it says | [observed] `questions-archive.md:5186` "Answered: [1] … the branch stays unmerged as reference"; the branch still exists at 75d08a94. |
| 40 | Name the 2026-10-30 cutoff before it bites | stale | [observed] Its condition ended: unit 3 of the owner-only questions change (01022de2) is merged and in the installed image, and the skill no longer files agent entries (`SKILL.md:117`). |
| 41 | Let a brief continue an existing hand branch | stale | [observed] The one branch behind the signal merged (086f08c8). The two hand worktrees left are the sandbox branch (not pursued, by decision-log row 88) and item 39's dropped branch. Not built; it comes back if a hand branch with the owner's go-ahead sits unbuilt while a slot is free. |
| 42 | Skip the health check after a docs-only gate merge | open (repeats 28) | Same rule as 28, for a merged build-loop branch. Fold the two into one line. |
| 43 | A hermetic test for the interview profile's preflight | open | [reported] No test names `profiles/interview/preflight.sh` (152 lines). The unit it was to pair with merged without one (9b8a0b34). |
| 44 | Check that code review follows decision 031's fact-check policy | open (smaller form) | [observed] Its signal is the owner's own feedback note of 2026-10-20 (roadmap lines 240-241), which the digest's owner-report pattern (`scripts/dev-cycle.sh:532`) does not match. [reported] The written rules agree with each other (decision 031, log row 63, `skills/code-review/SKILL.md:456-461`, `workflows/pr-prep.md:259`). Whether loops follow them is unread: few rubrics record it, and two say the loop ran one reviewer with no panel. |
| 45 | Union-merge the append-only review logs | open | [reported] `.gitattributes` has no such line. The cost changed shape: a conflict now costs one automatic send-back to the loop, not a hand-built merge branch. The gate's merge reads no checkout's attributes, so the line alone would not reach it. |
| 46 | Move the claude-home payload assembly behind one entrypoint | open | [reported] The two name lists still exist (`devcontainer-config/install.sh:146`, `link-claude-home.sh:50`) with no test that they agree. The Idea calls the harm already mitigated. |
| 47 | `cc-push` refuses a `#` word, and the remaining guide notes go | open | [observed] `guides/cc-isolated-usage.md:44-46` itself says other blocks "still carry" trailing `# …` notes that zsh passes as arguments; lines 243-246, 661, 689 and 723 do. `cc-push.sh` has no guard (reported). |
| 48 | The write guard's `ask` can turn a Bash deny into a prompt | open | [reported] The branch is still in the code (`hooks/guard-trusted-writes.py:543-546`). No test of `ask` against a deny rule is on record for any Claude Code version; that check runs on the host. |
| 49 | Claude Code can drop a whole settings file the auto-approve hook accepts | open | [reported] The hook's own comment still lists it as a residual (`hooks/auto-approve-allowed-commands.sh:87-91`). |
| 50 | The auto-approve hook reads project settings from its working directory's git root | open | [reported] Unchanged (`hooks/auto-approve-allowed-commands.sh:139-144`). Its first step, how Claude Code itself picks the project, cannot be looked up from the sandbox. |
| 51 | Show bidi and zero-width characters in install review diffs | open | [reported] `vis()` in `install.sh:157-164` still passes them. |
| 52 | A launcher flag to refresh the cached Claude Code layer | open | [reported] No flag; `guides/devcontainer-setup.md:387-399` documents the status quo (auto-update, or `claude update`). No friction reported. |
| 53 | An audit-dimension menu, extendable per project | open | [reported] Step 4b names one dimension. No full deep audit has been asked for since the owner chose the small one (Q-269 [1], observed at `questions-archive.md:6619`). |
| 54 | Brainstorm confidence routing | open | [reported] Not in step 5. Half of the owner's original answer ("about 70% goes to the questions doc") may be overtaken by decision 040, which keeps only owner items there; no line says so. |
| 55 | The rest of the build-loop audit | open (weak motive) | [reported] Not built. One of its two purposes, catching disguised commits, was ruled out of scope by the restriction audit of 2026-11-01, whose scope the owner accepted (Q-243 [1]). No case of a past merge that a fixed gate would now refuse is on record. |
| 56 | Build-loop future directions (send-back, per-project floor) | open (smaller form) | The send-back half is built for two refusal kinds (a conflict with main, and failure-pattern gaps the loop can fix): 723fae67, `SKILL.md:759-766` [observed]. Taking the floor from per-project settings is not built; only the additive "never" line exists. |
| 57 | `install.sh`'s archive honours replace refs | open | [reported] Not built (`install.sh:191-193`). Whether it is in scope is unsettled: the restriction audit put planted git state out of scope for the dev cycle's gate, but did not read the installer. |
| 58 | The live-verify hook: commits it does not see | open | [observed] `hooks/live-verify-gate.sh:73` lists staged files with `git diff --cached … || exit 0` in the hook's own directory; nothing reads the `-C DIR` the regex on line 65 accepts, nor a leading `cd DIR &&`. So a commit made into another checkout is checked against the hook directory's index, and outside any repo the hook passes. [inferred] Which directory Claude Code starts the hook in for a build loop is not recorded; if it is the orchestrator's checkout, loops' commits are not checked. The roadmap line says each case still fails closed later (at the bless diff and the host-tool check), and no missing trailer is on record. The Idea's other parts (`git commit PATH`, `-o`, `-i`, a shebang edit, quoted non-ASCII paths, `diff.relative`) are unbuilt too. |
| 59 | One owner for "the install dir" in `cc-isolated` | open (polish) | [reported] Still two sources (`cc-isolated.sh:81-83`, `:746-748`). The Idea says every hint already names the right directory. |
| 60 | Scoped deep audit | not an idea | The older half of item 13's log: ten dated lines from 2026-10-15 to 2026-11-02. Its one actionable part was asked and answered (Q-269 [1], the small audit, merged b3d3e8f4). Two things in it live nowhere else: see "Before deleting item 60" below. |
| 61 | The usage log records host or container | open | [reported] `hooks/log-usage.sh` writes no such field. The host and the container already write separate log files, so the missing piece is as much a host read as a field. |
| 62 | Doc-freshness check: refresh the 7 stale docs or loosen the rule | open | [reported] Still 7 of 7 stale by the check's own logic, reproduced with `git log --since`, not by running the check. |
| 63 | Fixtures for the unfixtured skills | open | [reported] 13 skills have no fixtures now (10 in the Idea). Its wait on watch Q-067 (when to regenerate the skill eval reports) ended: the owner chose to regenerate them all (Q-321 [2]) and they were. |
| 64 | Retire the stale idea-source row in `docs/dev-cycle.md` | open | [observed] The one row is still there (`docs/dev-cycle.md:89`). The cycle never writes that file; the owner, or a session they ask, commits it. |
| 65 | Author adjudication of contested rubric rows | open (smaller form) | [reported] Five such rows in four rubrics, four already marked fixed, so decision 028's trigger (three adjudicated wrong) cannot fire on today's rows if "fixed" counts as the author accepting the row. |
| 66 | The canon-instance script and proposal filter | built | [observed] `scripts/canon-instance.py` and its test exist (1d9d01b4); the owner chose one pass, not a standing filter (`questions-archive.md:6191` "Q-256: [2]"). Nothing remains. |
| 67 | Automate the failure-pattern harvest, or drop the "do not skip" line | stale | [observed] Answered by a third option: `questions-archive.md:4771` "Answered: [5]" (put both steps where build loops run, and check them), built as f91d7d09. |
| 68 | Narrow code-review's "default whenever a PR is prepared" description | open | [reported] The phrase is still in `skills/code-review/SKILL.md:8`. |
| 69 | Drop the `when:` frontmatter field repo-wide | open | [reported] 25 skill files still carry it and two tests require it. Editing a skill file makes its committed eval reports read stale until they are regenerated, which spends the owner's quota. |
| 70 | Review artifacts collide across branches | open (smaller form) | [reported] The skill still names undated files (`skills/code-review/SKILL.md:496,914`), but recent loops date and slug theirs, and the floor stops a loop that modifies an existing review file. |
| 71 | The digest shows unlanded cycle branches | open (smaller form, weak motive) | [reported] No such listing; no unlanded cycle branch exists today, since cycles land every iteration. |
| 72 | The digest flags landed Now items | built (by another route) | [observed] 22735b6e and b7ebe774: the digest lists every Now and Next item no open entry or watch names, and step 6 moves each finished one to Done (`SKILL.md:698-703`). The literal remedy (flag a Now item whose named commit is on main) is not built and has not been needed since. |
| 73 | Measure the D6 paste's share of an iteration's tokens | stale | [observed] The paste is gone: aeab6745 made it one line that runs a script in the image (`SKILL.md:55-58`). The decision it fed was made (`questions-archive.md:6581`, Q-270). |
| 74 | The release entry misses self-merges outside gate code | open | [observed] Step 0.1 still files the release entry only when gate-code paths differ (`SKILL.md:264-267`), while `docs/dev-cycle.md:55-56` says the entry flags self-merged subjects. |
| 75 | Set a locale the image has | built | [observed] 3db92077 (`devcontainer-config/Dockerfile:402-408`); no `setlocale` warning appeared in any command output of this session. |
| 76 | Let the orchestrator merge, or plan for a human merge each cycle | stale | [observed] The orchestrator lands its own branch every iteration (main's first-parent history holds cycle-branch merges from 2026-10-15 on; `docs/dev-cycle.md` reads "Build-loop policy: self-merge", the owner's answer to Q-103). What ended the 2026-10-14 refusal is not on record. |
| 77 | Reader-test high-stakes owner entries before filing | open (held) | [reported] The one trial it waited on ran (`docs/working/research-2026-11-18-rewrite-q278.md:67-121`) with simulated readers only and no recorded cost. Not built. |
| 78 | Flag an entry whose subject is renamed by a near-synonym | open | [reported] No check or rule; the note it cites is in the reader-testing findings, not in the owner profile. |
| 79 | Hold the reader-testing skills until a second real session | open (a hold, not a build item) | [reported] The hold is kept: no commit to either skill since 2026-11-18, and no second real-reader session is recorded here. One in another repo cannot be seen from this checkout. |
| 80 | Reader-test the weekly digest once against the owner profile | stale | [observed] The owner's real read replaced the simulated one: Q-327 [2] and the trial doc's 2026-11-20 lines record their words on the weekly digest, and the board now lists each repo's latest digest (8409f853). The test itself never ran. |

### Before deleting item 60

- Its last line proposes that the divergent-design table keep hard-constraint failures and soft-constraint costs in separate columns. `workflows/divergent-design.md` does not do this [observed: `rg 'separate columns|hard fails'` prints nothing] and the proposal is written nowhere else. If the log line goes, this becomes its own one-line Idea (a `workflows/` change, so a review unit).
- It names three October design records (43762305, 68287ee2, 6ee39f24) that pruned options on soft constraints alone. The small audit's sample did not include them [reported: `docs/working/research-2026-11-11-constraint-drift-audit.md:14-21`]. Item 13 already names the first two (roadmap line 142); carry 6ee39f24 there so the next audit's sample keeps all three.

## Open Ideas: what each would cost

Route: **self** means every path is off the floor and the unit can self-merge; **review** means a path is on the floor, so the owner gets one merge entry; **host** means a host step follows the merge (one terminal entry). Size: **lines** is a few lines; **unit** is one unit under about 400 lines; **units** is more than one. Items 23 to 45 and 61 to 80 were costed by subagents; I re-read the ones proposed for Next.

### No owner call needed before a build (26)

| # | Paths | Route | Size | Rides with, and did it come |
|---|---|---|---|---|
| 1 | step 8 of the skill | review (gate code) | lines | this audit; it lists the riders below |
| 2 | the skill's record template, plus one line in `scripts/lib/migrations.sh` (the template is fingerprinted) | review | lines | nothing; shares the template change with 16 |
| 4 | `guides/parallel-sessions.md` or `guides/README.md` | self | lines | "the next review unit that touches `guides/`": two such units were briefed after it was filed, and neither carried it |
| 5 | `guides/validation-gates.md:33` | self | lines | same rider as 4; same result |
| 6 | `scripts/lib/board-answer.sh` (`run_answer`), `test/scripts/board.bats` | review (under `scripts/lib/` by path), then the next release | lines | nothing |
| 7 | step 7 of the skill (the ready-for-review bullet) | review | lines | nothing |
| 8 | step 7 of the skill (`:879-883`) | review | lines | nothing |
| 9 | step 6 of the skill (the In flight bullet) | review | lines | nothing |
| 16 | the skill's record template (`:1003`), one migrations line, `test/scripts/build-loop-orchestrator.bats:663` | review | lines | "after Q-289 merges" (the step 8 change): it merged 2026-11-13 and nothing took this |
| 21 | step 0.1 or step 7 of the skill (one sentence on terminal entries) | review | lines | nothing |
| 26 | step 0.1 of the skill | review | lines | nothing; same family as 1 |
| 28, 42 | step 1 of the skill, perhaps a flag from `scripts/build-loop.sh` | review | lines to unit | nothing. Measure first: the health check reads docs, so the skip is not safe by construction (soft constraint S7) |
| 35 | the skill's wait paragraph (`:1148-1154`) | review | lines | Q-270, which came and took the other half |
| 37 | one clause in the skill | review | lines | nothing |
| 43 | a new test file, small seams in `profiles/interview/preflight.sh` | self | unit | "pairs with Next 4": that merged without it |
| 44 | one research doc (a read of recent loops' review runs) | self | unit | nothing |
| 46 | cheap half: one case in `test/link-claude-home-wiring.bats` | self | lines | nothing |
| 47 | guides half: `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`. Code half: `devcontainer-config/cc-push.sh`, `test/cc-push.bats` | guides: self. Code: self, then host (a host-only tool) | lines | nothing |
| 49 | smaller form: `hooks/auto-approve-allowed-commands.sh` refuses a byte-order mark and jq-only literals, with a test | self | lines | nothing |
| 58 | `hooks/live-verify-gate.sh`, `test/hooks/live-verify-gate.bats` | self by path (the cycle may prefer review: it is a gate's own logic); live only after the next install, and a hooks-only change files no release entry (item 74's gap) | unit | nothing |
| 62 | the seven docs, or `scripts/health-check.sh` and `guides/doc-freshness.md` | self (review only if the global instructions change) | unit, after a design pass | nothing |
| 68 | `skills/code-review/SKILL.md` description | review (a skill file) | lines | nothing; same file as 70 |
| 70 | `skills/code-review/SKILL.md:496-503,914` | review | lines | nothing; same file as 68 |
| 71 | `scripts/dev-cycle.sh`, its test | review | unit | nothing |
| 78 | a prose rule in the global instructions or the skill | review | lines | 77, same signal |

### An owner call, or a fact only the owner has, comes first (29 open items, and item 14)

"S1" below is the soft constraint in `docs/constraints.md` that security measures are proportionate and that gates defend against honest slips, not a deliberately hostile author.

| # | The call, in one line | Paths if built | Route and size |
|---|---|---|---|
| 3 | Do generated report output and review-run data count toward the unit size limits you set (decision-log row 62: about 400 changed code lines before review, about 800 inside the review loop)? A second code unit past 800 before 2026-12-08 fires that row's trigger. | `workflows/pr-prep.md` step 1a, perhaps `workflows/review-fix-loop.md` | review (`workflows/`), lines |
| 10 | May an approval carry to a new tip when the change against main is the same? It changes what your answer approves. | `scripts/build-loop.sh` (the approved merge), step 7 of the skill | review, unit |
| 14 | Do you mind one full health run after an answer you commit by hand? If not, drop this. | not known: the Idea names no concrete change | not known |
| 17 | Has a second registered repo with no questions doc appeared on your board? | `scripts/lib/board-collect.sh`, `test/scripts/board.bats`, `guides/cross-project-board.md` | review, lines |
| 22 | Which other repo, if any, should repeat the self-answer count (the cheap form reads its last 14 hand-written entries)? | none in this repo | a session there |
| 23, 24 | Held behind watch Q-301 (run, refuse or stop confining tests); either build would fire it. | 23: `scripts/run-tests.sh` and its test. 24: `scripts/confine-tests.sh`, a helper, its test, decision 017 | 23: self, unit. 24: review (a decision record), unit |
| 25 | Let the cycle read one runtime log file, or add one more line to each release paste? | the path-check scope rule in `scripts/lib/dev-cycle-read.sh`, `scripts/dev-cycle.sh`, step 2 of the skill; or none | review, unit or none |
| 30 | Should a review loop get one more read when its last round changed gate code (it bends the three-round cap)? | `workflows/review-fix-loop.md`, perhaps `workflows/pr-prep.md` | review (`workflows/`), unit |
| 31 | The Idea says only "size a brief against what its review costs". My reading of what is undecided: should a small unit get a lighter review? That overlaps the review re-evaluation you deferred. (Grouping same-file items into one brief needs no call: the cycle already does it, as in 1f14e270 and Next 4 below.) | step 8 of the skill, perhaps `workflows/pr-prep.md` step 1a | review, unit |
| 33 | Reverse the recorded "intended" on the batch-routing reminder firing for subagent reports, or leave it? | `hooks/batch-feedback-routing-reminder.sh` and its test | self, lines |
| 45 | A `merge=union` line in `.gitattributes` (a dot path the installer reads), to save sending a loop back once each time two branches append to the same log? | `.gitattributes`; `scripts/build-loop.sh` too if the gate is to honour it | review, lines or units |
| 48 | A host check: does a hook's `ask` override a deny rule on today's Claude Code? Then, if yes, should the guard deny instead? | `hooks/guard-trusted-writes.py`, `test/hooks/guard-trusted-writes.bats` | self, lines |
| 50 | How does Claude Code pick the project directory (a lookup outside the sandbox)? | `hooks/auto-approve-allowed-commands.sh` (`settings_files`) and its test | self, lines |
| 51 | Is a crafted bidi line in an install diff in scope, or a hostile-author case set aside under S1? | `devcontainer-config/install.sh` (`vis`), `test/install-host.bats` | self then host, lines |
| 52 | Drop? Auto-update already covers it and no friction is reported. | `devcontainer-config/cc-isolated.sh`, `guides/devcontainer-setup.md`, a test | self then host, lines |
| 53 | Which dimensions go on a deep-audit menu? No full audit has been asked for. | step 4b of the skill; a per-project list in `docs/dev-cycle.md` (your file) | review, unit |
| 54 | Your earlier answer sent ideas at about 70% confidence to the questions doc; decision 040 now keeps only your decisions there. Should those ideas go to the roadmap instead? | steps 5 and 6 of the skill | review, lines |
| 55 | Drop? No past merge is known that a fixed gate would now refuse. | `scripts/build-loop.sh` (a new mode), its tests, step 4 of the skill | review, unit |
| 56 | May a project's settings shrink the list of paths that always need your review? No repo has asked. | `scripts/lib/dev-cycle-read.sh` (`floor`), `scripts/build-loop.sh`, `docs/dev-cycle.md`, tests | review, units |
| 57 | Does "planted git state is out of scope" (S1) cover the installer's container-to-host step? | `devcontainer-config/install.sh` (`repo_git`, `git_state_gate`), `test/install-host.bats` | self then host, lines |
| 59 | Drop? Every hint already names the right directory. | `devcontainer-config/cc-isolated.sh`, `cc-push.sh`, their tests | self then host, lines |
| 61 | Is a recurring host read of the usage log worth deciding decision 015's drift trigger? | `hooks/lib/usage-common.sh`, `hooks/log-usage.sh`, their tests | self then host, lines to unit |
| 63 | Which of the 13 unfixtured skills deserve fixtures (8 are router stubs, by the subagent's count), and the quota for their report runs? | `test/skills/SKILL/` fixtures and runners, new test files | self, units |
| 64 | Remove the one dead idea-source row in `docs/dev-cycle.md` (your file; one line). | `docs/dev-cycle.md`, the idea-sources table | owner edit, lines |
| 65 | Does "fixed" on a contested rubric row count as you accepting it? If yes, the trigger reads "not fired" for good. | none (a note in the cycle record, or in decision 028) | none |
| 69 | Accept regenerating eval reports (about 180 runs) to drop the unused `when:` field, or wait for the next regeneration? | 25 `skills/*/SKILL.md` files, two test files, `scripts/health-check.sh`, `guides/skill-format-audit.md` | review, unit |
| 74 | File the release entry whenever `devcontainer-config/` differs too (more terminal entries), or narrow the sentence in `docs/dev-cycle.md`? | step 0.1 of the skill and `scripts/build-loop.sh`; or `docs/dev-cycle.md:55-56` | review, lines or unit |
| 77 | Is a reader-and-grader dispatch before a high-stakes entry worth its cost and delay? | the skill's entry-filing rules, or the global instructions | review, lines |
| 79 | Has a second real reader-testing session happened in another repo? | none | none |

Items 13 and 60 also end in an owner call (when to start a full deep audit), which the roadmap already states.

## Riders: every Idea that waits on another unit

Item 1 asks that this audit list them.

| # | Waits on | Did it come? |
|---|---|---|
| 4, 5 | the next review unit that touches `guides/` | Yes: two units briefed after both were filed (8d89a32b, 33abb585). Not attached. |
| 16 | the merge of the step 8 change (Q-289) | Yes, 2026-11-13 (f1238bdb). Not taken up. |
| 31 | "feeds Q-270" (the light-pass question) | Answered 2026-11-11 without it. |
| 35 | Q-270 | Answered; its unit took one half. |
| 43 | "pairs with Next 4" (the interview README fix) | Merged 2026-10-28 (9b8a0b34) without it. |
| 63 | watch Q-067 (report regeneration) | Closed as met; reports regenerated. The wait is over. |
| 77 | the Q-278 rewrite's own reader test | Ran 2026-11-18, simulated readers only. |
| 23, 24, 32 | watch Q-301 (the test-confinement question's return) | Open. Still waiting. |
| 12 | watch Q-276 | Closed as met; the question it returned (Q-278) was withdrawn unanswered. The live watch is Q-301. |

In seven of the nine rows the awaited unit or answer came. Five times the Idea was meant to travel with it and did not (rows 4 and 5, 16, 31, 43, and half of 35). That is the evidence for item 1.

## Design choices

### The proposed Next (divergent design, seeded with `docs/constraints.md`)

The choice: which of the 26 no-call items become Next. The brief's own constraint is to prefer what changes real use for the owner or other repos (soft constraint S5: value in real use outranks loop-internal metrics), and soft constraint S10 says to spend the owner's attention last. Hard constraints prune nothing here: every candidate can be tested in the sandbox (H3), and none adds a judgment-based gate (H4).

Candidates, grouped where items share a file and a route:

| Candidate | Items | Real use (S5) | Owner attention (S10) | Size | Evidence strength |
|---|---|---|---|---|---|
| A. Guide fixes | 4, 5, 47 (guides half) | Strong: guide examples that fail when pasted, in every installing repo | None: self-merge | lines | Observed |
| B. Fact-check policy read | 44 | Strong: the owner reported it; review subagents are 36% to 43% of a build loop's tokens, in every repo that runs code review | None: a self-merged read | unit | The owner's note; the written rules agree; practice unread |
| C. Board `answer` paste line | 6 | Strong: the owner's own board loses the text to paste | One merge entry, then the next release | lines | Observed |
| D. Owner-facing entry fixes in the skill | 7, 8, 26, with rider rule 1 | Medium: three things the owner now finds out late | One merge entry, then the next release | lines | Observed, two recurred |
| E. Live-verify hook sees the commit's checkout | 58 | Medium: no missing trailer on record, and the host's re-bless still catches a miss | None if self-merged; live after the next install | unit | Observed in code; the hook's start directory is inferred |
| F. Interview preflight test | 43 | Medium: a host script with no test, no failure on record | None | unit | Observed |
| G. Record-template tidy | 2, 16 | Weak: loop-internal | One merge entry | lines | Observed |
| H. Doc-freshness design pass | 62 | Weak: mostly loop-internal | None | unit | Reproduced by hand |
| I. Small hook and test hardening | 46, 49 | Weak: no incident on record | None | lines | Reported |
| J. Health-run skip | 28, 42 | Weak, and needs a measurement first (soft constraint S7) | One merge entry | lines | Reported |

Path A (one set dominates). A, B, C and D each beat E to J on the brief's first criterion, real use. B has a second reason no other candidate has: it is the one no-call Idea whose signal is the owner's own report, and step 6 of the skill says such an Idea "does not stay unranked" (`skills/dev-cycle/SKILL.md:694`). E is the nearest miss: it costs the owner nothing, but nothing has gone wrong and a later check covers it, where D names two recurrences the owner met. The order inside the four follows attention cost first (A and B spend none), then how directly the owner feels it (C is their own tool; D is four small changes behind one merge entry). Confidence that these four belong ahead of the rest: high for A, B and C, medium for D over E. Confidence in the order: medium, and it matters little, since three slots are free. No question for the owner: the list sits below the one Next item the owner ranked and reorders nothing.

The brief asks for at most four open Ideas. I propose four units instead, because seven of the Ideas involved are a few lines in a file another shares, and a unit each would cost a review each. If the cycle reads the limit strictly, the four Ideas are the first named in each unit: items 47 (guides half), 44, 6 and 8.

### Choices with fewer than three options

- Read all 80 alone, or fan out: fanned out to four read-only subagents, then re-read every verdict that moves a line. A single reader would have filled its context before the last quarter.
- An Idea whose one instance has ended but whose capability was never built (27, 32, 41): called stale, with what brings it back, since the brief defines stale as "its signal no longer exists". Item 17 says "build only if a second appears" in its own text, so it stays open and held. Items 15 and 19 are nearer "asked and answered" than stale; the action is the same.
- Plan and checkpoint docs: not written. The brief makes this doc the whole output, and the three earlier research-only loops did the same.

## Review

One review round and a confirming pass (iterations 1 and 2 of the review-fix loop's 3; it exits on clean convergence, with no finding left open). A fresh reviewer (given this doc, the brief and the worktree, not the audit's working notes) re-derived all 7 built and all 12 stale verdicts from the code and the records, checked the parked, dropped and log rows, recounted the tables, checked every commit hash, re-read the code behind the proposed Next, and sampled 18 open rows. It overturned no verdict. Its findings, all fixed in the commit after this doc's first:

- Two errors: the Summary said 21 lines leave Ideas (it is 19, plus two folds), and one stale reason gave a wrong date for when the orchestrator began landing its own branches.
- The guide riders were "passed over five times": only two units were briefed after both riders existed. Corrected in four places.
- Three of the seven "move to Done" entries are already in Done; the list now says so, so the cycle does not write duplicates.
- Item 58 was framed as a new and unmitigated finding. The roadmap line already names the `git -C` case and its later backstop, and no missing trailer is on record. It left Next for the nearest-miss place.
- Item 44 was left out of Next although its signal is the owner's own report. It is now Next 2.
- The owner-call line for item 31 contradicted Next 4 (both group small items); the line now asks only what is undecided.
- The Next list now says it holds four units, not four Ideas, and each has its "why it outranks" line.
- The owner-call table gained its paths column; thirteen bare labels were glossed; five line citations were a few lines off.

A confirming pass by the same reviewer on the fix commit found every earlier finding fixed but one line, and one new error: Next 2 stated the fact-check policy without its final pass at three runs, so a brief written from it would have counted a conforming final pass as drift. That, the invariant line, two citations and seven wording points are fixed in the commit after. It found nothing the fixes broke.

Not checked by either read: the count of router stubs in item 63, and items 65 and 77 beyond the subagent's report.

## For the dev cycle

These four lists are written to be applied as they stand. Titles are the roadmap's own, so each line can be found by its bold text.

### 1. Ideas that are built: delete the Idea; add a Done line only where none exists

Done already has it (delete the Idea, write nothing):

1. "Give the D12 doc item a deadline to brief alone": the decision-log row it names merged in 00e2e663, and the general rule that a waiting item goes alone after two cycle records merged in f1238bdb; both are in Done (roadmap lines 699-705).
2. "`test/rubric-selection.bats` looks load-sensitive": 8daaa173 (Done line 446).
3. "Q-079 — canon-instance script and proposal filter": 1d9d01b4, after the owner chose one pass and no standing filter (Q-256 [2]) (Done lines 772-774).

Done has the unit but not this fix (add the commit to that line):

4. "Keep a loop's tests from writing the sandbox's shell history": 43bad29b, inside the "Three dev-cycle skill fixes" unit (Done lines 768-771, merge 1f14e270).

Not in Done (move the line there with its commit):

5. "Move finished history out of Now": b7ebe774.
6. "The digest flags landed Now items": 22735b6e and b7ebe774 (built as "items no open entry or watch names").
7. "Set a locale the image has": 3db92077.

Also record, in the text of two Ideas that stay: "Say what a fallback wakeup does, and keep corrected trigger evidence" has its trigger half built (804bb02e); and in "Build-loop future directions (plan D4, D5)", the half that sends a refused branch back to its loop once before asking the owner is built (723fae67), for a conflict with main and for a missing failure-pattern line.

### 2. Remove as stale, each with its reason

1. "Say what "a cycle" is in decision 040's ask-count trigger": the owner was asked (Q-341) and chose to reopen the decision; the reopen concluded "no change" (c3698169), and an open watch (Q-355) now holds the per-day reading.
2. "A sandboxed worktree line in the live check": the owner decided on 2026-11-12 not to bring back the Bash sandbox (decision-log row 88), so there is no live check to add a line to.
3. "Brief the sandbox gaps' research now": that research merged (d6b9206e), and the same decision closed the subject.
4. "A trial needs a closing step": the second trial set was closed by its own end-of-set entries (Q-286, Q-327), and no trial is running.
5. "A brief quotes a hard constraint whole": its one signal went to the owner in Q-274 (the question of how far the self-answering plan goes), who chose to build nothing. The open watch Q-301 returns the run-or-refuse question to the owner; if they then refuse the exception, this rule has its first case and comes back.
6. "Retarget the deferred review re-evaluation at the model now in use": both texts it named are gone. So the deferred ask is not lost, change the last sentence of "Check that code review follows decision 031's k policy" from "Re-evaluating k under Opus 5.5" to "Re-evaluating k and the lite review under the model in use".
7. "Name the 2026-10-30 cutoff before it bites": the change it waited for (01022de2, the third unit of the owner-only questions doc) is merged and installed.
8. "Let a brief continue an existing hand branch": the one branch behind it merged (086f08c8) and no hand branch waits.
9. "Automate the failure-pattern harvest, or drop the "do not skip" line": the owner chose a third option, to put both steps where build loops run and check them at the gate (Q-226 [5]); built as f91d7d09.
10. "Measure the D6 paste's share of an iteration's tokens": the pasted block was replaced by a one-line call (aeab6745).
11. "Let the orchestrator merge, or plan for a human merge each cycle": the orchestrator lands its own branch every iteration.
12. "Reader-test the weekly digest once against the owner profile": the owner's own read of the digest (Q-327) replaced it.

Tidy, with no line lost:

- Fold "Skip the health check after a docs-only gate merge" into "Skip the health rerun for docs-only `other` commits" (one idea, two commit classes), and add "measure first: the health check reads docs".
- Merge "Scoped deep audit" into "The next deep audit's sample": move line 171 (the stray 2026-11-21 line under the release-entry Idea) there, and carry the one October hash that item does not already name (6ee39f24). Keep the proposal that the divergent-design table hold hard-constraint failures and soft-constraint costs in separate columns as a one-line Idea of its own.
- Optional, since it edits a parked line the brief says to leave: in "Models answer their own questions from the repo's docs", "watch Q-276 fires" now names a closed watch; the live one is Q-301.
- "Record out-of-cycle session answers through `--answered`" stays until the owner answers line C3 below.

### 3. Proposed Next, ranked: four units, none needing an owner call first

1. **Fix the guides' pasted examples and add two missing sentences** (Ideas "cc-push refuses a `#` word, and the remaining guide notes go", guides half only; "Say in `guides/` that the cycle picks up a brief the owner writes by hand"; "Gate 1a's "Who commits" paragraph names the dropped git environment variables"). Motive: `guides/cc-isolated-usage.md:44-46` admits its own example blocks carry trailing notes that zsh passes as arguments, and two one-sentence riders were not attached to either unit briefed after them. First step: a brief with `Paths: guides/` that moves each trailing `# …` note in `guides/cc-isolated-usage.md` (lines 243-246, 661, 689, 723) and `guides/devcontainer-setup.md` out of the command line, and adds the two sentences. Why first: it reaches other repos, self-merges and spends none of the owner's attention.
2. **Read whether code review follows the fact-check policy the owner set** (Idea "Check that code review follows decision 031's k policy"). Motive: the owner's feedback note of 2026-10-20 saw three fact-check runs on every review pass. The policy is three on the first pass, one in each fix round, and three again on the final confirming pass (decision 031 as amended by decision-log row 63; the Idea's own text predates that amendment and says one on the final pass). Review subagents are 36% to 43% of a build loop's tokens (`docs/working/research-2026-11-11-cycle-token-cost.md:248-250`). The written rules agree with the policy, so the open half is practice. First step: one research-only brief that counts fact-check runs per pass in the last ten merged loops, from the fact-check report files under `docs/reviews/` (25 dated November, named by pass) and the loops' rubrics, and says "follows", or names where it drifts. A final pass at three is the policy working, not drift. It does not re-evaluate the policy; that stays deferred until the owner is asked. Why second: it is the only no-call Idea the owner reported, it costs no owner attention, and its answer applies in every repo that runs code review.
3. **The board's `answer` prints the text to paste when it stops early** (Idea "`answer` prints the paste line when it stops on an unexpected status 1"). Motive: on a failed `cd` or `mkdir` the owner sees a count of answers not written and no text to paste. First step: a failing case in `test/scripts/board.bats` for each of the two bare calls (`cd -- "$p"` at `scripts/lib/board-answer.sh:203`, `mkdir "$d"` at `:206`), then give each its own "not written" exit; the status alone cannot tell them apart, since the "not written" printer also exits 1. Why third: it is the owner's own tool and a few lines, but it costs one merge entry (the file is under `scripts/lib/`, which always needs the owner's review) and reaches the host only with the next release.
4. **Three owner-facing fixes in the dev-cycle skill, with the rider rule** (Ideas "An approved merge refused for the main checkout's state files one terminal entry"; "`--check` flags a code-touching review brief with no committed rubric"; "Things waiting for a release need a list of their own"; "A brief carries the "rides with" Ideas its paths touch"). Motive: each is something the owner now learns late (an approved merge retried in silence for two days, a merge entry with no review record, a release that ran without the lines a watch needed), and five riders in this audit were passed over when the unit they waited for came. First step: one review brief on `skills/dev-cycle/SKILL.md`, a few lines per item. The one-sentence Ideas on the same file may ride ("Step 6 stages a closed brief after its `Applied:` edit", "Give the skill a portable way to pass a list of names to a check", the wakeup half of "Say what a fallback wakeup does"). Why fourth: two of its signals recurred, but it is four changes behind one merge entry and is live only at the next release.

Not proposed, though no owner call blocks them. The nearest miss is "live-verify-gate: commits it does not see" (58): its first step would be one test in `test/hooks/live-verify-gate.bats` that runs the hook from outside a repo for `git -C REPO commit` and for `cd REPO && git commit` on a staged boundary file; a pass closes only that clause of the Idea, and a plan that changes the hook lists the bypass families first, as the repo's rule for enforcement logic asks. The rest stay in Ideas: the interview preflight test (43: no failure on record), the record-template pair (2, 16: loop-internal), the doc-freshness design pass (62), the two small hardening items (46, 49), the code-review skill wording (68, 70), the unlanded-branch listing (71: none exists today), the health-run skip (28: measure first), the sentence on terminal entries that grow by dated appends (21: no recurrence since 2026-11-18) and the near-synonym flag (78: it shares its signal with the reader-test Idea in line B10 below).

### 4. Ideas that need an owner call before anything is built

One question could cover them: each line below, numbered, with a default, so the owner can answer "defaults" or name the lines to change. Suggested shape for the cycle to file: a single judgment entry, "Twenty-eight roadmap Ideas need a word from you before a loop touches them; here is each with what I would do if you say nothing", with the three groups as its body and the options build these / drop these / park the rest. The lines below name 30 Ideas. Two (line B13) wait on a watch and need no answer, so the question covers 28.

**A. Drop unless you object (no signal since filing):**

- A1. "A launcher flag to refresh the cached Claude Code layer": auto-update already does it.
- A2. "One owner for "the install dir" in cc-isolated": every hint already names the right directory.
- A3. "The rest of the build-loop audit": no past merge is known that a fixed gate would refuse.
- A4. "Build-loop future directions", the unbuilt half (letting a project's settings shrink the list of paths that always need your review): no repo has asked for it.
- A5. "The batch-routing reminder fires on a subagent's hand-back": recorded as intended in the override log.
- A6. "An audit-dimension menu, extendable per project": no full audit has been asked for.

**B. A choice only you can make (default: park, nothing is built):**

- B1. "Say whether generated output counts toward the unit size cap": do report output and review-run data count toward the unit size limits? Dated: a second code unit past the in-loop limit of about 800 lines before 2026-12-08 reopens the size rule (decision-log row 62's trigger: two units past the limit in 14 days).
- B2. "An approval carries to a new tip whose change against main is unchanged": may it?
- B3. "One more read when a review loop's last round changed gate code": worth bending the three-round cap?
- B4. "Size a brief against what its review costs": the Idea does not say how; read as "should a small unit get a lighter review?", it belongs with the review re-evaluation you deferred.
- B5. "Union-merge the append-only review logs": a `.gitattributes` line, to save sending a loop back once each time two branches append to the same log?
- B6. "The release entry misses self-merges outside gate code": more release entries, or a narrower sentence in `docs/dev-cycle.md`?
- B7. "Give a decision's runtime-log trigger a readable route": let the cycle read that one log file, or add one more line to each release paste?
- B8. "Brainstorm confidence routing": your earlier answer sent ideas at about 70% confidence to the questions doc; decision 040 now keeps only your decisions there. Should those ideas go to the roadmap instead?
- B9. "Show bidi and zero-width characters in install review diffs" and "install.sh's archive honors replace refs": are these in scope for the installer, or cases that need a deliberately hostile author, which the constraints set aside?
- B10. "Reader-test high-stakes owner entries before filing": worth a dispatch and a delay per such entry?
- B11. "Fixtures for dev-cycle and the 9 other unfixtured skills" and "Finish skill-format-audit F1": both spend your quota on report runs; which skills, and now or at the next regeneration?
- B12. "Author adjudication of Contested-Soundness rubric rows": five review-rubric rows were marked contested and four are now marked fixed. Does "fixed" count as you accepting the finding? If yes, decision 028's trigger cannot fire on them.
- B13. Not part of the question: "A Landlock tier in `scripts/confine-tests.sh`" and "`scripts/run-tests.sh` runs the confinement probe" are held behind watch Q-301 (the test-confinement question's return); there is nothing to answer until it fires.

**C. A fact or a step only you have (default: wait):**

- C1. "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt": one host check of `ask` against a deny rule on today's Claude Code.
- C2. "The hook reads project settings from its working directory's git root": how Claude Code picks the project directory (a lookup outside the sandbox).
- C3. "Record out-of-cycle session answers through `--answered`": do you mind one full health run after an answer you commit by hand? If not, it is dropped.
- C4. "The board treats a repo with no `docs/working/` as not tracked": has a second such repo appeared on your board?
- C5. "Hold the reader-testing skills until a second real session": has one happened in another repo?
- C6. "Repeat the self-answer measurement in another repo": which repo, if any?
- C7. "Usage log records host vs container": is a recurring host read of the log worth it? It is the only way to decide decision 015's trigger on work drifting back to the host.
- C8. "Retire the stale idea-source row in `docs/dev-cycle.md`": the file is yours; the edit is one table row.

## Files read

Last verified: 2026-11-25

docs/roadmap.md
docs/constraints.md
docs/dev-cycle.md
docs/failure-patterns.md
docs/audiences/owner.md
docs/decisions/log.md
docs/decisions/040-questions-doc-owner-only.md
docs/working/briefs/2026-11-25-roadmap-ideas-audit.md
docs/working/briefs/closed/2026-11-23-validation-gates-literal-pathspecs.md
docs/working/cycles/cycle-2026-11-2*.md
docs/working/questions.md
docs/working/questions-archive.md
docs/working/watching.md
docs/working/trials/2026-11-06-attention-and-trust.md
docs/working/research-2026-11-01-restriction-audit.md
docs/working/research-2026-11-11-self-answer-measure.md
docs/working/research-2026-11-11-cycle-token-cost.md
docs/working/research-2026-11-11-constraint-drift-audit.md
docs/working/research-2026-11-07-confine-tests-situation.md
docs/working/idea-log.md
docs/reviews/override-log.md
docs/decisions/017-polyglot-test-hermeticity.md
docs/decisions/028-escalation-second-channel.md
docs/decisions/031-review-loop-tier-and-factcheck-policy.md
docs/working/research-2026-11-18-rewrite-q278.md
docs/working/research-2026-11-20-harness-feedback-triage.md
docs/working/plan-build-loop-handoff.md
skills/dev-cycle/SKILL.md
skills/code-review/SKILL.md
workflows/research-plan-implement.md
workflows/pr-prep.md
workflows/review-fix-loop.md
workflows/divergent-design.md
scripts/build-loop.sh
scripts/dev-cycle.sh
scripts/self-improvement.sh
scripts/lib/dev-cycle-read.sh
scripts/lib/board-answer.sh
scripts/lib/si-commit.sh
scripts/run-tests.sh
scripts/confine-tests.sh
scripts/health-check.sh
hooks/live-verify-gate.sh
hooks/guard-trusted-writes.py
hooks/auto-approve-allowed-commands.sh
hooks/batch-feedback-routing-reminder.sh
hooks/log-usage.sh
devcontainer-config/Dockerfile
devcontainer-config/install.sh
devcontainer-config/link-claude-home.sh
devcontainer-config/cc-push.sh
devcontainer-config/cc-isolated.sh
guides/cc-isolated-usage.md
guides/devcontainer-setup.md
guides/validation-gates.md
profiles/interview/preflight.sh
test/scripts/build-loop-orchestrator.bats
test/scripts/board.bats
test/hooks/live-verify-gate.bats
