# Research: the roadmap's Ideas, audited against today's code

- **Goal**: Say for every item under `## Ideas` in `docs/roadmap.md` whether it is already built, stale or still open, with evidence, and give the dev cycle four short lists it can apply without asking.
- **Problem framing**: Ideas has grown to 80 lines that no step re-reads, so finished and overtaken items hide the few worth building while build-loop slots sit empty. Considered and discarded: "the cycle lacks ideas and needs a better brainstorm" (the slots were empty for want of a *ready* item, and this audit finds ready ones already in the list).
- **Project state**: this branch delivers one research doc and no other change · standalone, feeding the dev cycle's roadmap step · not blocked (cite: `docs/working/briefs/2026-11-25-roadmap-ideas-audit.md`)
- **Task status**: complete (research written and reviewed; the dev cycle applies the lists in the last section)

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

So 21 of 80 lines (26%) can leave Ideas today, and two more are one log split across two places. Of the 55 open items, 26 need no owner call before a build and 29 wait on a call, or on a fact only the owner has. Most of the 26 are a few lines each. The honest reading is that few Ideas are worth a unit on their own: four units are proposed for Next, and they take 9 of the 26 (12 if three one-sentence riders go along).

One finding goes beyond bookkeeping. Item 58 (the hook that asks for a `Live-verified:` trailer when a commit changes a sandbox-boundary file) reads the staged files of the directory the hook runs in. Build loops are told to start every command with `cd WORKTREE &&`, so their commits are probably checked against the orchestrator's checkout, not their own. That is read from the code, not run; a ten-line test would settle it. It is proposed as Next 3.

## How the audit was done

- I read `docs/roadmap.md` whole at b54d9d30, `docs/constraints.md`, `docs/dev-cycle.md` and step 6 of `skills/dev-cycle/SKILL.md`.
- Four read-only research subagents each took a slice of the list (items 1 to 21, 22 to 45, 46 to 60, 61 to 80) and checked each item against the code, the decision log and the questions archive with `git`, `rg` and file reads.
- I then re-read the evidence myself for every verdict that would move or delete a roadmap line: all 7 built, all 12 stale, the 3 parked or dropped, and the 2 logs. For open items I spot-checked the line citations of the ones proposed for Next. Line numbers in open rows that I did not re-read are marked "(reported)".
- Nothing was run but `git`, `rg` and reads. No test was needed for a verdict. Every "built" below is a commit on this branch's history and a code or doc line, not a test run.
- Tags: [observed] means read directly; [inferred] means derived from what was read; where neither holds the row says what would tell.

## What exists

- **The list.** `docs/roadmap.md` lines 65 to 413: 80 `- **…**` items, with one line of prose in the middle ("Unranked. Each names the signal that motivates it.", line 173).
- **What already moves an Idea.** Step 6 of the dev-cycle skill (`skills/dev-cycle/SKILL.md:721-734`) moves an Idea to Now only when it names a harness-feedback entry or an owner report; the digest finds those by pattern (`scripts/dev-cycle.sh:518-535`). Every other Idea waits until someone picks it. Nothing re-reads Ideas for staleness.
- **What already expires a rider.** Step 8 (`skills/dev-cycle/SKILL.md:911-913`) lets a Now or Next item that "rides with" another unit go alone after two cycle records. It does not read Ideas, so an Idea's rider never expires (item 1).
- **The self-merge floor.** A build loop's change lands without the owner unless a path is on the floor: instruction files and `SKILL.md` files, dot paths, the gate's own code (`scripts/build-loop.sh`, `d6.sh`, `dev-cycle.sh`, `questions.sh`, everything under `scripts/lib/` and `skills/dev-cycle/`; `GATE_CODE` at `scripts/lib/dev-cycle-read.sh:1052`), truth files (`docs/constraints.md`, `docs/dev-cycle.md`, `docs/decisions/`, `docs/human-author/`, `docs/failure-patterns.md`; `truthrule`, line 998), the cycle's own files, and everything under `workflows/` (the "never" line in `docs/dev-cycle.md`). The route column below uses this.
- **Host steps.** A commit touching a sandbox-boundary file under `devcontainer-config/` needs a `Live-verified:` trailer, and one touching a host-only tool (`cc-push.sh`, `cc-verify.sh`, `cc-gitdir.sh`, `cc-exit-scan.sh`) needs `Host-tool-tested:` (`hooks/live-verify-gate.sh:83,91`). Step 8 briefs the code and files the host run as one terminal entry after the merge.

## Invariants

- This loop changes no roadmap line, question, watch, brief (beyond its own Status line) or code. [observed: `git diff --stat b54d9d30..HEAD` lists only this doc and the brief]
- A parked or dropped Idea stays as it is: the roadmap grammar keeps it in Ideas with the owner answer behind it (`skills/dev-cycle/SKILL.md:687-691`).
- The roadmap's preamble and `## ` headings never change, and a brief a line names stays named (`skills/dev-cycle/SKILL.md:738-741`); the lists at the end move or delete Ideas lines only.
- Re-ranking that would reorder the owner's stated priorities is asked, not done (`skills/dev-cycle/SKILL.md:735-736`). The proposed Next below sits under the owner's one existing Next item and reorders nothing.

## Prior art

- Three earlier research-only loops produced one doc ending in "For the dev cycle" that the cycle applied: the harness-feedback triage (aa91635c), the herald friction triage (8ffddfaf) and the reopen of decision 040 (c3698169). This doc follows their shape.
- The cycle bundled small same-file skill fixes into one review unit once before ("Three dev-cycle skill fixes", 1f14e270). Next 4 below reuses that pattern.

## Gotchas

- Failure-pattern grep: FP-089, FP-153, FP-176, FP-184 (see Prior failures)
- The grep was `grep -inE 'roadmap|brainstorm|counts-written|count-claims|recollection' docs/failure-patterns.md`.
- Line 171 of the roadmap ("2026-11-21 (iteration 2026-11-21-0815): step 4b fired on 3422221b …") sits under item 21 but belongs to item 13, the deep-audit log. Commit 6c719cdd appended it at the end of the list instead of under its item.
- Item 12 (parked) says it comes back "only if watch Q-276 fires". That watch closed as met on 2026-11-11 (`docs/working/watching.md:218-227`) without the owner refusing anything. The question it carried now waits behind the open watch Q-301 (when the test-confinement script's run-or-refuse question can return to the owner).
- A Done line is a pointer, not proof. Two items the Done section seems to cover are only partly built (35, 56), and one it does not mention is built (75).
- The floor allows `guides/` to self-merge, but the cycle briefed the last guide edit as a review unit (`docs/working/briefs/closed/2026-11-23-validation-gates-literal-pathspecs.md:27`). The brief does not say why. The cycle picks the policy when it writes a brief.

### Prior failures

- FP-153 (counts written from recollection, not command output) and FP-089 (count claims drifting across documents): the counts in this doc come from the table below, recounted by script from its verdict cells before the commit. The brief's "77" against today's 80 is this class.
- FP-176 (the brainstorm trigger counted the brainstorm's own output): the three Ideas added by the iteration that proposed this audit are audited like the rest, not skipped, so the list is the base commit's and not the brief's.
- FP-184 (a held roadmap item printed as unheld because one file was missing): for each "waits on" or "parked" item I read the questions archive *and* the watching file, since a hold can live in either.

## Verdicts, one row per Idea

In the roadmap's order. "Q-NNN" is an entry in `docs/working/questions-archive.md` (answered) or `docs/working/watching.md` (a watch) unless the row says otherwise; each is glossed where it first matters. Commit hashes are on this branch's history. "The skill" means `skills/dev-cycle/SKILL.md`.

| # | Idea (shortened) | Verdict | Evidence |
|---|---|---|---|
| 1 | A brief carries the "rides with" Ideas its paths touch | open | [observed] Step 8's rider expiry (`SKILL.md:911-913`) covers Now and Next items only. Five merges touched `guides/` on 2026-11-24 (f96bdadd, 65c65bc5, 7df8055c, 8d89a32b, 33abb585) and neither guide rider (items 4, 5) rode. |
| 2 | The cycle record's `1.` line gives the health check's warning count | open | [observed] The record template line (`SKILL.md:995`) has no warning field. The 24 warnings are being fixed separately (brief `2026-11-25-restamp-test-strategy-reports.md`). |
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
| 16 | Align the record template's `8.` line with step 8's new rule | open | [observed] The template (`SKILL.md:1003`) still reads "why each free slot stayed free"; step 8 (`:916-919`) asks for each held item and its hold. It waited on Q-289's merge, which came on 2026-11-13 (f1238bdb). |
| 17 | The board treats a repo with no `docs/working/` as not tracked | open (held by its own clause) | [reported] Unchanged (`scripts/lib/board-collect.sh:48`). The Idea says build only if a second such repo appears; none is on record, and only the owner's host registry would show one. |
| 18 | A sandboxed worktree line in the live check | stale | [observed] Decision-log row 88 (`docs/decisions/log.md:111`, 2026-11-12): the Bash sandbox is not pursued, so the live check this line would join checks something main no longer has. |
| 19 | Brief the sandbox gaps' research now | stale | [observed] The research was briefed and merged the same day (d6b9206e), and row 88 then closed the subject. |
| 20 | Give the D12 doc item a deadline to brief alone | built | [observed] The item itself merged in the small-records unit (00e2e663), and the deadline became a general rule in f1238bdb (`SKILL.md:911-913`). |
| 21 | Keep a release entry's live-check history in a linked working doc | open (smaller form) | [reported] The exact signal is gone (release entries carry no live-check history now). The wider problem, a terminal entry grown by dated appends, is the worst misreading named in the owner profile (`docs/audiences/owner.md:187`); no recurrence since 2026-11-18. Smaller form: one sentence. |
| 22 | Repeat the self-answer measurement in another repo | open | [observed] The owner's own note on Q-274 suggests it. It needs a session in another repo; nothing in this repo changes. |
| 23 | `scripts/run-tests.sh` runs the confinement probe and confines itself | open (held) | [reported] Not built. A new caller of `scripts/confine-tests.sh` is condition (c) of the open watch Q-301 (`watching.md:87`), which returns the run-or-refuse question to the owner; in this image the probe finds no tool, so the change would ship inert. |
| 24 | A Landlock tier in `scripts/confine-tests.sh` | open | [reported] Not built. It needs an amendment to decision 017 (test hermeticity), and a working tier would also fire watch Q-301. |
| 25 | Give a decision's runtime-log trigger a readable route | open (smaller form) | [reported] The paste alternative ran once (Q-255 answered 0 failures, `questions-archive.md:8750`), but the cycle is back to "cannot tell" (`docs/working/cycles/cycle-2026-11-25.md:38`). |
| 26 | Things waiting for a release need a list of their own | open | [reported] Step 0.1 rewrites the release entry whole each iteration with no slot for riders (`SKILL.md:268-271`, observed). It recurred on 2026-11-24: the release for Q-367 ran without the pasted lines a watch was waiting for (`cycle-2026-11-24.md:400`). |
| 27 | A trial needs a closing step | stale | [observed] The second trial set was closed by two end-of-set entries (`questions-archive.md:7217` Q-286, `:8847` "Q-327: [2] T9 T11 T12"), and `docs/working/trials/2026-11-06-attention-and-trust.md:32` records that no trial is running. No written step exists; if a third set starts, one line in its trial doc naming its end date and closing entry covers it. |
| 28 | Skip the health rerun for docs-only `other` commits | open | [reported] Step 1 skips only when every commit since the last run is a cycle land (`SKILL.md:418-421`). |
| 29 | Keep a loop's tests from writing the sandbox's shell history | built | [observed] 43bad29b put `env -u HISTFILE` on the one test that starts an interactive shell (`test/scripts/build-loop-orchestrator.bats:610-611`); `rg` finds no other interactive shell under `test/`. A general guard in `scripts/run-tests.sh` would be belt and braces, not needed. |
| 30 | One more read when a review loop's last round changed gate code | open | [reported] `workflows/review-fix-loop.md:24-49` has no rule for a fix made after the last review. The Idea asks for a divergent-design pass. |
| 31 | Size a brief against what its review costs | open | [reported] Step 8 has no sizing rule. The question it fed (Q-270, the light pass) was answered and built without it. The token study backs the signal (`docs/working/research-2026-11-11-cycle-token-cost.md:248-250`). |
| 32 | A brief quotes a hard constraint whole | stale (least sure of the twelve) | [observed] Its one signal, Q-272, went to the owner inside Q-274 as a stronger rule ("a brief may not put a hard constraint's requirement out of scope", option [2]) and the owner chose [1], build nothing. The closed watch Q-275 dropped the rule for want of a confirmed case (`watching.md:231`). The dispatch prompt already quotes `docs/constraints.md` whole (`scripts/build-loop.sh:2153`). What would revive it: the owner refusing the exception when watch Q-301 returns the question. |
| 33 | The batch-routing reminder fires on a subagent's hand-back | open | [reported] The hook's header says it fires on every prompt by intent and asks for a new decision before narrowing; `docs/reviews/override-log.md:109` records "Won't-Fix (intended)". |
| 34 | `test/rubric-selection.bats` looks load-sensitive | built | [observed] 8daaa173; `scripts/self-improvement.sh:394-399` carries the fix and its reason. |
| 35 | Say what a fallback wakeup does, and keep corrected trigger evidence | open (smaller form) | The trigger half is built (804bb02e, `SKILL.md:1020-1021`: one verdict per trigger per full cycle; reported). The wakeup sentence is not (`SKILL.md:1148-1149`). |
| 36 | Retarget the deferred review re-evaluation at the model now in use | stale | [observed] Both texts it wanted changed are gone: the Next item it names is Done (358c2332) and watch Q-067 closed (`watching.md:198-200`). The deferred re-evaluation survives only in item 44's last sentence. |
| 37 | Give the skill a portable way to pass a list of names to a check | open | [reported] No such clause in the skill; sessions here still run zsh. |
| 38 | Move finished history out of Now | built | [observed] b7ebe774 added step 6's rule that every iteration moves a finished Now or Next item to Done (`SKILL.md:698-703`). Now holds one item today against nine in the signal. |
| 39 | Dropped 2026-10-30: the remote-name parsing branch | dropped, as it says | [observed] `questions-archive.md:5186` "Answered: [1] … the branch stays unmerged as reference"; the branch still exists at 75d08a94. |
| 40 | Name the 2026-10-30 cutoff before it bites | stale | [observed] Its condition ended: unit 3 of the owner-only questions change (01022de2) is merged and in the installed image, and the skill no longer files agent entries (`SKILL.md:117`). |
| 41 | Let a brief continue an existing hand branch | stale | [observed] The one branch behind the signal merged (086f08c8). The two hand worktrees left are the sandbox branch (not pursued, row 88) and item 39's dropped branch. Not built; it comes back if a hand branch with the owner's go-ahead sits unbuilt while a slot is free. |
| 42 | Skip the health check after a docs-only gate merge | open (repeats 28) | Same rule as 28, for a merged build-loop branch. Fold the two into one line. |
| 43 | A hermetic test for the interview profile's preflight | open | [reported] No test names `profiles/interview/preflight.sh` (152 lines). The unit it was to pair with merged without one (9b8a0b34). |
| 44 | Check that code review follows decision 031's fact-check policy | open (smaller form) | [reported] The written rules agree with each other (decision 031, log row 63, `skills/code-review/SKILL.md:456-461`, `workflows/pr-prep.md:259`). Whether loops follow them is unread: few rubrics record it, and two say the loop ran one reviewer with no panel. |
| 45 | Union-merge the append-only review logs | open | [reported] `.gitattributes` has no such line. The cost changed shape: a conflict now costs one automatic send-back to the loop, not a hand-built merge branch. The gate's merge reads no checkout's attributes, so the line alone would not reach it. |
| 46 | Move the claude-home payload assembly behind one entrypoint | open | [reported] The two name lists still exist (`devcontainer-config/install.sh:146`, `link-claude-home.sh:50`) with no test that they agree. The Idea calls the harm already mitigated. |
| 47 | `cc-push` refuses a `#` word, and the remaining guide notes go | open | [observed] `guides/cc-isolated-usage.md:44-46` itself says other blocks "still carry" trailing `# …` notes that zsh passes as arguments; lines 243-246, 661, 689 and 723 do. `cc-push.sh` has no guard (reported). |
| 48 | The write guard's `ask` can turn a Bash deny into a prompt | open | [reported] The branch is still in the code (`hooks/guard-trusted-writes.py:543-546`). No test of `ask` against a deny rule is on record for any Claude Code version; that check runs on the host. |
| 49 | Claude Code can drop a whole settings file the auto-approve hook accepts | open | [reported] The hook's own comment still lists it as a residual (`hooks/auto-approve-allowed-commands.sh:89-93`). |
| 50 | The auto-approve hook reads project settings from its working directory's git root | open | [reported] Unchanged (`hooks/auto-approve-allowed-commands.sh:139-144`). Its first step, how Claude Code itself picks the project, cannot be looked up from the sandbox. |
| 51 | Show bidi and zero-width characters in install review diffs | open | [reported] `vis()` in `install.sh:157-164` still passes them. |
| 52 | A launcher flag to refresh the cached Claude Code layer | open | [reported] No flag; `guides/devcontainer-setup.md:387-399` documents the status quo (auto-update, or `claude update`). No friction reported. |
| 53 | An audit-dimension menu, extendable per project | open | [reported] Step 4b names one dimension. No full deep audit has been asked for since the owner chose the small one (Q-269 [1], observed at `questions-archive.md:6619`). |
| 54 | Brainstorm confidence routing | open | [reported] Not in step 5. Half of the owner's original answer ("about 70% goes to the questions doc") may be overtaken by decision 040, which keeps only owner items there; no line says so. |
| 55 | The rest of the build-loop audit | open (weak motive) | [reported] Not built. One of its two purposes, catching disguised commits, was ruled out of scope by the restriction audit (Q-243 [1]). No case of a past merge that a fixed gate would now refuse is on record. |
| 56 | Build-loop future directions (send-back, per-project floor) | open (smaller form) | The send-back half is built for two refusal kinds (a conflict with main, and failure-pattern gaps the loop can fix): 723fae67, `SKILL.md:759-766` [observed]. Taking the floor from per-project settings is not built; only the additive "never" line exists. |
| 57 | `install.sh`'s archive honours replace refs | open | [reported] Not built (`install.sh:191-193`). Whether it is in scope is unsettled: the restriction audit put planted git state out of scope for the dev cycle's gate, but did not read the installer. |
| 58 | The live-verify hook: commits it does not see | open | [observed] `hooks/live-verify-gate.sh:73` lists staged files with `git diff --cached` in the hook's own directory; nothing reads the `-C DIR` the regex on line 65 accepts, nor a leading `cd DIR &&`. [inferred] So a commit made into another checkout is checked against the wrong index. What would tell: a test that runs the hook from outside a repo for `git -C REPO commit` on a staged boundary file. |
| 59 | One owner for "the install dir" in `cc-isolated` | open (polish) | [reported] Still two sources (`cc-isolated.sh:81-83`, `:746-748`). The Idea says every hint already names the right directory. |
| 60 | Scoped deep audit | not an idea | The older half of item 13's log: ten dated lines from 2026-10-15 to 2026-11-02. Its one actionable part was asked and answered (Q-269 [1], the small audit, merged b3d3e8f4). Two things in it live nowhere else: see "Before deleting item 60" below. |
| 61 | The usage log records host or container | open | [reported] `hooks/log-usage.sh` writes no such field. The host and the container already write separate log files, so the missing piece is as much a host read as a field. |
| 62 | Doc-freshness check: refresh the 7 stale docs or loosen the rule | open | [reported] Still 7 of 7 stale by the check's own logic, reproduced with `git log --since`, not by running the check. |
| 63 | Fixtures for the unfixtured skills | open | [reported] 13 skills have no fixtures now (10 in the Idea). The wait on Q-067 ended: reports were regenerated on the owner's Q-321 [2]. |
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
| 76 | Let the orchestrator merge, or plan for a human merge each cycle | stale | [observed] The orchestrator lands its own branch every iteration (main's first-parent history; `docs/dev-cycle.md` "Build-loop policy: self-merge", from Q-103 [2]). What ended the 2026-10-14 refusal is not on record. |
| 77 | Reader-test high-stakes owner entries before filing | open (held) | [reported] The one trial it waited on ran (`docs/working/research-2026-11-18-rewrite-q278.md:67-121`) with simulated readers only and no recorded cost. Not built. |
| 78 | Flag an entry whose subject is renamed by a near-synonym | open | [reported] No check or rule; the note it cites is in the reader-testing findings, not in the owner profile. |
| 79 | Hold the reader-testing skills until a second real session | open (a hold, not a build item) | [reported] The hold is kept: no commit to either skill since 2026-11-18, and no second real-reader session is recorded here. One in another repo cannot be seen from this checkout. |
| 80 | Reader-test the weekly digest once against the owner profile | stale | [observed] The owner's real read replaced the simulated one: Q-327 [2] and the trial doc's 2026-11-20 lines record their words on the weekly digest, and the board now lists each repo's latest digest (8409f853). The test itself never ran. |

### Before deleting item 60

- Its last line proposes that the divergent-design table keep hard-constraint failures and soft-constraint costs in separate columns. `workflows/divergent-design.md` does not do this [observed: `rg 'separate columns|hard fails'` prints nothing] and the proposal is written nowhere else. If the log line goes, this becomes its own one-line Idea (a `workflows/` change, so a review unit).
- It names three October design records (43762305, 68287ee2, 6ee39f24) that pruned options on soft constraints alone. The small audit's sample did not include them [reported: `docs/working/research-2026-11-11-constraint-drift-audit.md:14-21`]. Carry the three hashes into item 13 so the next audit's sample keeps them.

## Open Ideas: what each would cost

Route: **self** means every path is off the floor and the unit can self-merge; **review** means a path is on the floor, so the owner gets one merge entry; **host** means a host step follows the merge (one terminal entry). Size: **lines** is a few lines; **unit** is one unit under about 400 lines; **units** is more than one. Items 23 to 45 and 61 to 80 were costed by subagents; I re-read the ones proposed for Next.

### No owner call needed before a build (26)

| # | Paths | Route | Size | Rides with, and did it come |
|---|---|---|---|---|
| 1 | step 8 of the skill | review (gate code) | lines | this audit; it lists the riders below |
| 2 | the skill's record template, plus one line in `scripts/lib/migrations.sh` (the template is fingerprinted) | review | lines | nothing; shares the template change with 16 |
| 4 | `guides/parallel-sessions.md` or `guides/README.md` | self | lines | "the next review unit that touches `guides/`": it came five times and the rider was not attached |
| 5 | `guides/validation-gates.md:33` | self | lines | same rider as 4; same result |
| 6 | `scripts/lib/board-answer.sh` (`run_answer`), `test/scripts/board.bats` | review (under `scripts/lib/` by path), then the next release | lines | nothing |
| 7 | step 7 of the skill (the ready-for-review bullet) | review | lines | nothing |
| 8 | step 7 of the skill (`:879-883`) | review | lines | nothing |
| 9 | step 6 of the skill (the In flight bullet) | review | lines | nothing |
| 16 | the skill's record template (`:1003`), one migrations line, `test/scripts/build-loop-orchestrator.bats:663` | review | lines | "after Q-289 merges": it merged 2026-11-13 and nothing took this |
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
| 58 | `hooks/live-verify-gate.sh`, `test/hooks/live-verify-gate.bats` | self by path (the cycle may prefer review: it is a gate's own logic) | unit | nothing |
| 62 | the seven docs, or `scripts/health-check.sh` and `guides/doc-freshness.md` | self (review only if the global instructions change) | unit, after a design pass | nothing |
| 68 | `skills/code-review/SKILL.md` description | review (a skill file) | lines | nothing; same file as 70 |
| 70 | `skills/code-review/SKILL.md:496-503,914` | review | lines | nothing; same file as 68 |
| 71 | `scripts/dev-cycle.sh`, its test | review | unit | nothing |
| 78 | a prose rule in the global instructions or the skill | review | lines | 77, same signal |

### An owner call, or a fact only the owner has, comes first (29 open items, and item 14)

| # | The call, in one line | If built: route and size |
|---|---|---|
| 3 | Do generated report output and review-run data count toward the 800-line unit cap you set (decision-log row 62)? A second code unit past 800 before 2026-12-08 fires that row's trigger. | review (`workflows/`), lines |
| 10 | May an approval carry to a new tip when the change against main is the same? It changes what your answer approves. | review, unit |
| 14 | Do you mind one full health run after an answer you commit by hand? If not, drop this. | not known |
| 17 | Has a second registered repo with no questions doc appeared on your board? | review, lines |
| 22 | Which other repo, if any, should repeat the self-answer count (the cheap form reads its last 14 hand-written entries)? | a session there |
| 23, 24 | Held behind watch Q-301 (run, refuse or stop confining tests); either build would fire it. | self or review, unit |
| 25 | A read allowance for one runtime log, or one more line in each release paste? | review, unit or none |
| 30 | Should a review loop get one more read when its last round changed gate code (it bends the three-round cap)? | review (`workflows/`), unit |
| 31 | May the cycle group small same-area items into one brief to cut review cost? | review, unit |
| 33 | Reverse the recorded "intended" on the batch-routing reminder firing for subagent reports, or leave it? | self, lines |
| 45 | A `merge=union` line in `.gitattributes` (a dot path the installer reads), for one saved re-dispatch per log conflict? | review, lines or units |
| 48 | A host check: does a hook's `ask` override a deny rule on today's Claude Code? Then, if yes, should the guard deny instead? | self, lines |
| 50 | How does Claude Code pick the project directory (a lookup outside the sandbox)? | self, lines |
| 51 | Is a crafted bidi line in an install diff in scope, or a hostile-author case set aside under S1? | self then host, lines |
| 52 | Drop? Auto-update already covers it and no friction is reported. | self then host, lines |
| 53 | Which dimensions go on a deep-audit menu? No full audit has been asked for. | review, unit |
| 54 | Does "about 70% confidence goes to the questions doc" still stand after decision 040? | review, lines |
| 55 | Drop? No past merge is known that a fixed gate would now refuse. | review, unit |
| 56 | May a project's settings shrink the self-merge floor? No repo has asked. | review, units |
| 57 | Does "planted git state is out of scope" (S1) cover the installer's container-to-host step? | self then host, lines |
| 59 | Drop? Every hint already names the right directory. | self then host, lines |
| 61 | Is a recurring host read of the usage log worth deciding decision 015's drift trigger? | self then host, lines to unit |
| 63 | Which of the 13 unfixtured skills deserve fixtures (8 are router stubs), and the quota for their report runs? | self, units |
| 64 | Remove the one dead idea-source row in `docs/dev-cycle.md` (your file; one line). | owner edit, lines |
| 65 | Does "fixed" on a contested rubric row count as you accepting it? If yes, the trigger reads "not fired" for good. | none |
| 69 | Accept regenerating eval reports (about 180 runs) to drop the unused `when:` field, or wait for the next regeneration? | review, unit |
| 74 | File the release entry whenever `devcontainer-config/` differs too (more terminal entries), or narrow the sentence in `docs/dev-cycle.md`? | review, lines or unit |
| 77 | Is a reader-and-grader dispatch before a high-stakes entry worth its cost and delay? | review, lines |
| 79 | Has a second real reader-testing session happened in another repo? | none |

Items 13 and 60 also end in an owner call (when to start a full deep audit), which the roadmap already states.

## Riders: every Idea that waits on another unit

Item 1 asks that this audit list them.

| # | Waits on | Did it come? |
|---|---|---|
| 4, 5 | the next review unit that touches `guides/` | Yes, five times on 2026-11-24. Not attached. |
| 16 | Q-289's merge | Yes, 2026-11-13 (f1238bdb). Not taken up. |
| 31 | "feeds Q-270" (the light-pass question) | Answered 2026-11-11 without it. |
| 35 | Q-270 | Answered; its unit took one half. |
| 43 | "pairs with Next 4" (the interview README fix) | Merged 2026-10-28 (9b8a0b34) without it. |
| 63 | watch Q-067 (report regeneration) | Closed as met; reports regenerated. The wait is over. |
| 77 | the Q-278 rewrite's own reader test | Ran 2026-11-18, simulated readers only. |
| 23, 24, 32 | watch Q-301 (the test-confinement question's return) | Open. Still waiting. |
| 12 | watch Q-276 | Closed without firing; the live watch is Q-301. |

In seven of the nine rows the awaited unit or answer came. Five times the Idea was meant to travel with it and did not (rows 4 and 5, 16, 31, 43, and half of 35). That is the evidence for item 1.

## Design choices

### The proposed Next (divergent design, seeded with `docs/constraints.md`)

The choice: which of the 26 no-call items become Next, at most four. The brief's own constraint is to prefer what changes real use for the owner or other repos (soft constraint S5), and S10 says to spend the owner's attention last. Hard constraints prune nothing here: every candidate can be tested in the sandbox (H3), and none adds a judgment-based gate (H4).

Candidates, grouped where items share a file and a route:

| Candidate | Items | Real use (S5) | Owner attention (S10) | Size (S8) | Evidence strength |
|---|---|---|---|---|---|
| A. Guide fixes | 4, 5, 47 (guides half) | Strong: guide examples that fail when pasted, in every installing repo | None: self-merge | lines | Observed |
| B. Board `answer` paste line | 6 | Strong: the owner's own board loses the text to paste | One merge entry, then the next release | lines | Observed |
| C. Live-verify hook sees the commit's checkout | 58 | Medium: this repo's boundary changes can skip their trailer | None if self-merged | unit | Inferred; first step settles it |
| D. Owner-facing entry fixes in the skill | 7, 8, 26, with rider rule 1 | Medium: three things the owner now finds out late | One merge entry, then the next release | lines | Observed, two recurred |
| E. Record-template tidy | 2, 16 | Weak: loop-internal | One merge entry | lines | Observed |
| F. Interview preflight test | 43 | Medium: a host script with no test, no failure on record | None | unit | Observed |
| G. Fact-check policy read | 44 | Medium: review is the largest cost, but this is a read | None | unit | Partial |
| H. Doc-freshness design pass | 62 | Weak: mostly loop-internal | None | unit | Reproduced by hand |
| I. Small hook and test hardening | 46, 49 | Weak: no incident on record | None | lines | Reported |
| J. Health-run skip | 28, 42 | Weak, and needs a measurement first (S7) | One merge entry | lines | Reported |

Path A (one set dominates). A, B, C and D each beat E to J on the brief's first criterion, real use, and none costs more than one merge entry. F is the nearest miss: it has no failure on record, where C names a mechanism and D two recurrences. The order inside the four follows attention cost first (A and C spend none), then evidence (A is observed, C is inferred, so A leads), then B before D because B is one small change and D is four. Confidence that these four belong ahead of the rest: high. Confidence in the order of B, C and D: medium, and it matters little, since three slots are free. No question for the owner: the list sits below the one Next item the owner ranked and reorders nothing.

### Choices with fewer than three options

- Read all 80 alone, or fan out: fanned out to four read-only subagents, then re-read every verdict that moves a line. A single reader would have filled its context before the last quarter.
- An Idea whose one instance has ended but whose capability was never built (27, 41): called stale, with what brings it back, since the brief defines stale as "its signal no longer exists". Item 17 says "build only if a second appears" in its own text, so it stays open and held.
- Plan and checkpoint docs: not written. The brief makes this doc the whole output, and the three earlier research-only loops did the same.

## Review

One independent reviewer (a fresh agent with this doc and the worktree, not the audit's working notes) re-derived a sample of verdicts from the code and checked the counts and lists against the table. Its findings and what changed are in the commit after this doc's first; the doc as merged holds the corrected text.

## For the dev cycle

These four lists are written to be applied as they stand. Titles are the roadmap's own, so each line can be found by its bold text.

### 1. Move from Ideas to Done, each with its commit

1. "Give the D12 doc item a deadline to brief alone": 00e2e663 (the item) and f1238bdb (the general two-record expiry in step 8).
2. "Keep a loop's tests from writing the sandbox's shell history": 43bad29b.
3. "`test/rubric-selection.bats` looks load-sensitive": 8daaa173. (Done already has its line; delete the Idea.)
4. "Move finished history out of Now": b7ebe774.
5. "Q-079 — canon-instance script and proposal filter": 1d9d01b4, after the owner's Q-256 [2] (one pass, no standing filter).
6. "The digest flags landed Now items": 22735b6e and b7ebe774 (built as "items no open entry or watch names").
7. "Set a locale the image has": 3db92077.

Also record, in the text of two Ideas that stay: "Say what a fallback wakeup does, and keep corrected trigger evidence" has its trigger half built (804bb02e); and "Build-loop future directions (plan D4, D5)" has its send-back half built (723fae67) for conflicts and failure-pattern gaps.

### 2. Remove as stale, each with its reason

1. "Say what "a cycle" is in decision 040's ask-count trigger": asked as Q-341, answered [1], and settled by c3698169 with watch Q-355.
2. "A sandboxed worktree line in the live check": decision-log row 88 ended the sandbox it would check.
3. "Brief the sandbox gaps' research now": that research merged (d6b9206e) and row 88 closed the subject.
4. "A trial needs a closing step": the second set was closed by its own end-of-set entries (Q-286, Q-327), and no trial is running.
5. "A brief quotes a hard constraint whole": its one signal went to the owner in Q-274, who chose to build nothing; watch Q-301 brings the matter back if it returns.
6. "Retarget the deferred review re-evaluation at the model now in use": both texts it named are gone; in "Check that code review follows decision 031's k policy", change "under Opus 5.5" to "under the model in use".
7. "Name the 2026-10-30 cutoff before it bites": unit 3 (01022de2) is merged and installed.
8. "Let a brief continue an existing hand branch": the one branch behind it merged (086f08c8) and no hand branch waits.
9. "Automate the failure-pattern harvest, or drop the "do not skip" line": the owner chose a third option (Q-226 [5]), built as f91d7d09.
10. "Measure the D6 paste's share of an iteration's tokens": the paste was replaced by a one-line call (aeab6745).
11. "Let the orchestrator merge, or plan for a human merge each cycle": the orchestrator has landed its own branches since 2026-10-17.
12. "Reader-test the weekly digest once against the owner profile": the owner's own read of the digest (Q-327) replaced it.

Tidy, with no line lost:

- Fold "Skip the health check after a docs-only gate merge" into "Skip the health rerun for docs-only `other` commits" (one idea, two commit classes), and add "measure first: the health check reads docs".
- Merge "Scoped deep audit" into "The next deep audit's sample": move line 171 (the stray 2026-11-21 line under the release-entry Idea) and the three October hashes (43762305, 68287ee2, 6ee39f24) there, and keep the separate-columns proposal as a one-line Idea of its own.
- In "Models answer their own questions from the repo's docs", replace "watch Q-276 fires" with "watch Q-301 returns the question and the owner refuses the exception".
- "Record out-of-cycle session answers through `--answered`" stays until the owner answers the grouped question below (line C3).

### 3. Proposed Next, ranked (four; all need no owner call first)

1. **Fix the guides' pasted examples and add two missing sentences** (Ideas "cc-push refuses a `#` word, and the remaining guide notes go", guides half only; "Say in `guides/` that the cycle picks up a brief the owner writes by hand"; "Gate 1a's "Who commits" paragraph names the dropped git environment variables"). Motive: `guides/cc-isolated-usage.md:44-46` admits its own example blocks carry trailing notes that zsh passes as arguments, and two one-sentence riders were passed over by five units. First step: a brief with `Paths: guides/` that moves each trailing `# …` note in `guides/cc-isolated-usage.md` (lines 243-246, 661, 689, 723) and `guides/devcontainer-setup.md` out of the command line, and adds the two sentences. It outranks the rest because it reaches other repos, self-merges and spends none of the owner's attention.
2. **The board's `answer` prints the text to paste when it stops early** (Idea "`answer` prints the paste line when it stops on an unexpected status 1"). Motive: on a failed `cd` or `mkdir` the owner sees a count of answers not written and no text to paste. First step: a failing case in `test/scripts/board.bats` for a status-1 stop, then the mapping in `run_answer`. One merge entry (the file is under `scripts/lib/`), and it reaches the host with the next release.
3. **Check whether the live-verify hook sees a commit made into another checkout** (Idea "live-verify-gate: commits it does not see"). Motive: the hook reads the index of its own directory, and every build loop commits with `cd WORKTREE && git commit`, so the trailer gate may be inert for loops (hard constraint H2: nothing ships present but inert). First step: one test in `test/hooks/live-verify-gate.bats` that runs the hook from outside a repo for `git -C REPO commit` and for `cd REPO && git commit` on a staged `devcontainer-config/init-firewall.sh` change. If the hook exits 0, fix it in the same unit; if it blocks, record that and close the Idea.
4. **Three owner-facing fixes in the dev-cycle skill, with the rider rule** (Ideas "`--check` flags a code-touching review brief with no committed rubric"; "An approved merge refused for the main checkout's state files one terminal entry"; "Things waiting for a release need a list of their own"; "A brief carries the "rides with" Ideas its paths touch"). Motive: each is something the owner now learns late (a merge entry with no review record, an approved merge retried in silence for two days, a release that ran without the lines a watch needed), and five riders in this audit were passed over when the unit they waited for came. First step: one review brief on `skills/dev-cycle/SKILL.md`, a few lines per item. The one-sentence Ideas on the same file may ride ("Step 6 stages a closed brief after its `Applied:` edit", "Give the skill a portable way to pass a list of names to a check", the wakeup half of "Say what a fallback wakeup does"). One merge entry; live at the next release.

Not proposed, though no owner call blocks them: the record-template pair (2, 16: loop-internal), the interview preflight test (43: no failure on record; the next best), the fact-check policy read (44), the doc-freshness design pass (62), the two small hardening items (46, 49), the code-review skill wording (68, 70), the unlanded-branch listing (71: none exists today), the health-run skip (28: measure first), the sentence on terminal entries that grow by dated appends (21: no recurrence since 2026-11-18) and the near-synonym flag (78: it shares its signal with the reader-test Idea in line B10 below). They stay in Ideas.

### 4. Ideas that need an owner call before anything is built

One question could cover them: each line below, numbered, with a default, so the owner can answer "defaults" or name the lines to change. Suggested shape for the cycle to file: a single judgment entry, "Twenty-eight roadmap Ideas need a word from you before a loop touches them; here is each with what I would do if you say nothing", with the three groups as its body and the options build these / drop these / park the rest. The count: 30 Ideas appear below (the 29 open ones and "Record out-of-cycle session answers"), and line B13's two are held by a watch and are not part of the question.

**A. Drop unless you object (no signal since filing):**

- A1. "A launcher flag to refresh the cached Claude Code layer": auto-update already does it.
- A2. "One owner for "the install dir" in cc-isolated": every hint already names the right directory.
- A3. "The rest of the build-loop audit": no past merge is known that a fixed gate would refuse.
- A4. "Build-loop future directions", the per-project floor half: no repo has asked for it.
- A5. "The batch-routing reminder fires on a subagent's hand-back": recorded as intended in the override log.
- A6. "An audit-dimension menu, extendable per project": no full audit has been asked for.

**B. A choice only you can make (default: park, nothing is built):**

- B1. "Say whether generated output counts toward the unit size cap": does report output and review-run data count toward your 800-line cap? Dated: a second code unit past 800 before 2026-12-08 fires decision-log row 62's trigger.
- B2. "An approval carries to a new tip whose change against main is unchanged": may it?
- B3. "One more read when a review loop's last round changed gate code": worth bending the three-round cap?
- B4. "Size a brief against what its review costs": may the cycle group small same-area items into one brief?
- B5. "Union-merge the append-only review logs": a `.gitattributes` line for one saved re-dispatch per conflict?
- B6. "The release entry misses self-merges outside gate code": more release entries, or a narrower sentence in `docs/dev-cycle.md`?
- B7. "Give a decision's runtime-log trigger a readable route": a read allowance, or one more line in each release paste?
- B8. "Brainstorm confidence routing": does the 70% half still stand after decision 040?
- B9. "Show bidi and zero-width characters in install review diffs" and "install.sh's archive honors replace refs": are these in scope for the installer, or hostile-author cases set aside under S1?
- B10. "Reader-test high-stakes owner entries before filing": worth a dispatch and a delay per such entry?
- B11. "Fixtures for dev-cycle and the 9 other unfixtured skills" and "Finish skill-format-audit F1": both spend your quota on report runs; which skills, and now or at the next regeneration?
- B12. "Author adjudication of Contested-Soundness rubric rows": does "fixed" count as you accepting the row?
- B13. Not part of the question: "A Landlock tier in `scripts/confine-tests.sh`" and "`scripts/run-tests.sh` runs the confinement probe" are held behind watch Q-301 (the test-confinement question's return); there is nothing to answer until it fires.

**C. A fact or a step only you have (default: wait):**

- C1. "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt": one host check of `ask` against a deny rule on today's Claude Code.
- C2. "The hook reads project settings from its working directory's git root": how Claude Code picks the project directory (a lookup outside the sandbox).
- C3. "Record out-of-cycle session answers through `--answered`": do you mind one full health run after an answer you commit by hand? If not, it is dropped.
- C4. "The board treats a repo with no `docs/working/` as not tracked": has a second such repo appeared on your board?
- C5. "Hold the reader-testing skills until a second real session": has one happened in another repo?
- C6. "Repeat the self-answer measurement in another repo": which repo, if any?
- C7. "Usage log records host vs container": is a recurring host read of the log worth it?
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
