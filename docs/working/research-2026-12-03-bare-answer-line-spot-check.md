# Research: how answers written under a bare Q-NNN: line have worked

Brief: `docs/working/briefs/2026-12-03-bare-answer-line-spot-check.md` (research only; this doc and, in the last commit, the brief's Status line are the whole diff).
Branch: research/bare-answer-line-spot-check, dispatched at 80ac03bb.
Failure-pattern grep: FP-197, FP-199 (the answers-file parser and the board reading a listing line back as an answer); context only, since this branch changes no code. No entry matches "clarification lost" or "answer recorded late".

## Motive and question

The owner, answering Q-415 (whether the gate should read the line after a bare `Q-NNN:` as the answer; answered [1], keep it as is): "I usually separate lines when I think clarification is needed; if the delay is buying extra consideration that's working as intended. Probably worth examining how well that's worked, at least a spot check." The question here is whether, when the owner wrote the answer on the lines below a bare `Q-NNN:`, the cycle recorded the option and the note, and then did what the note asked.

## Sources

Read at 80ac03bb: item 4 of `docs/working/research-2026-12-02-check-answer-follow-ups.md`; the 19 tracked answers files `scripts/dev-cycle.sh --check-path 'docs/human-author/answers-*'` printed `ok` for (the untracked files in the shared checkout were not read); `docs/working/questions-archive.md`; `docs/working/cycles/*.md` (records start 2026-10-02); the briefs, `docs/roadmap.md`, `docs/dev-cycle.md` and `docs/constraints.md`; the commits named below.

Recount: the 19 files hold 124 answer lines, 56 of them bare (`^(- )?Q-[0-9]+:[[:space:]]*$`), matching the earlier research. Per file (bare/all): 9-17-26-2 9/9, 9-18 3/3, 9-20 9/24, 9-23 4/5, 9-23-2 3/8, 9-25 1/4, 9-27 2/6, 9-28 3/8, 9-28-2 2/2, 9-30 1/3, 10-6 0/4, 10-7 1/2, 10-12 5/7, 10-16 8/17, 10-22 1/8, 10-28 1/7, 11-20 3/3, 11-23 0/4, 9-17 0/0.

## How the sample was picked

23 of the 56 bare lines, picked by reading every bare line and choosing, file by file, those whose body adds the most to an option (a note, a condition, a question back, a request to rewrite), plus three terminal pastes where the owner's prose or a result list carries meaning (Q-082, Q-084, Q-176) and one plain paste (Q-169) for the latest October file. It is a judgment pick weighted to notes, not every such line: 33 bare lines are left out: 17 are terminal output or a quoted message (Q-011 three times, the 9-17-26-2 one with an owner-drafted docstring after its output, Q-012 and Q-019 in 9-18, Q-045, Q-049 twice, Q-053, Q-066, Q-082 in 9-28-2, Q-086, Q-126, Q-156, Q-196, Q-255, Q-302) and 16 carry owner prose (Q-009, Q-014, Q-016, Q-019 in 9-17-26-2, Q-020, Q-023, Q-025, Q-028, Q-039, Q-040, Q-084 in 9-28-2, Q-130, Q-138, Q-162, Q-170, Q-179). The review's fact-check read six of those (Q-020, Q-025, Q-040, Q-138, Q-170, Q-179) and found each note recorded; the rest are untraced. The sample's cases sit in 12 of the 16 files that have a bare line: 9-18, 10-22 and 10-7 hold only pastes, and 9-28-2's two entries (Q-082, Q-084) are sampled through their other answers, in 9-28 and 9-30. Spread: September 14 cases (pre-cycle), October 8, November 1.

Three research subagents traced the cases (7, 7 and 9; the session's own process, not recorded in the repo); the tracing was spot-checked here against the archive lines, the 2026-10-17 cycle record, the roadmap at f4a31b9a and the recording commits' bodies. Line numbers are at 80ac03bb.

Design choices: none with three or more viable options. The sample rule follows the brief's weighting; a random sample was the alternative and would have spent about a third of its draws on pastes that carry no clarification.

## Cases

Verdict words are the brief's: acted on (the clarification), recorded but not acted on, lost, misread. "Answers file" is `docs/human-author/answers-<date>.txt`; "archive" is `docs/working/questions-archive.md`.

| # | Case (answers file:line) | What the owner wrote | Recorded as (archive line) | What the cycle did | Verdict |
|---|---|---|---|---|---|
| 1 | Q-022 (9-17-26-2:4) | no option, a reason: "Lite review attestation means ~nothing ... the only purpose of lite review is to save tokens" | :610 "[2], on your reasoning that a lite-review attestation means ~nothing" | 5c823edf fixed the hang and left the attestation gaps open, as the reason implies | acted on (option inferred, the inference stated) |
| 2 | Q-012 (9-17-26-2:32) | question back: "IIUC this requires some action in a container with lean egress, but I don't see what action" | :735 "Answering 'I don't see what action'": entry admits its framing was wrong, re-routed to a terminal paste | owner ran it (9-18 file); 10c4bf659 pinned the elan checksums | acted on |
| 3 | Q-021 (9-17-26-2:48) | "Archive is usually preferred over delete." | :710 "archive" | b1e38997 renamed the DROP route ARCHIVE, into the tracked top-level `archive/` tree | acted on |
| 4 | Q-024 (9-20:5) | conditional: "Is it a logical claim ...? If so, fix. ... Or is it an empirical claim ...? If so, no action" | :787 "fix: it was a logical gap" | 8d61ee7 added market-sizing to draft-review's critic list (the condition checked first) | acted on |
| 5 | Q-035 (9-20:33) | "inclined to [1], but if ... 'install' are common and annoying, we can consider other options" | :959 "[1] ... Reopen if read-only install matches get annoying" | 4c7a2bb built [1]; the reopen condition came back as Q-048 (:1208) | acted on |
| 6 | Q-038 (9-20:40) | "[2], and look for other references to morning-summary.md that should be redirected" | :1015 "[2] ... Three more DD passages ... now point here" | ebfdda8d1 redirected them; the references left at that commit are the self-improvement run's summary file and historical records, which the record says were left alone on purpose | acted on |
| 7 | Q-041 (9-20:50) | no option: "should be fine to merge" as long as the notes carry "a discoverable TODO or a revisit trigger", and "check that the description of 'must address' sp[e]cifies this" | :1068 "[1], conditioned" | d659fa9 and 6eb89cd put the condition in the rubric and pr-prep | acted on (option inferred) |
| 8 | Q-050 (9-23:1) | "[2] is intended" plus "the symlink connection should be deprecated in favor of ... copying after a human bless via install.sh" | :1204 option and direction quoted | a35470b plan, Q-054, decision 037, 6793b79; `install.sh` copies at 80ac03bb | acted on |
| 9 | Q-054 (9-23-2:31) | "[2] is preferable; I *will* forget to add flags to install.sh" | :1406 "[2], a plain run offers every target", reason quoted | 29cdd16, 6793b79: no flags | acted on |
| 10 | Q-059 (9-25:1) | neither option: "a false dichotomy; can we not test via ... equivalence of the proposed command to some static script?" | :1555 "neither", quoted | divergent design 3376144 recommended the owner's idea; re-asked as Q-063, built | acted on |
| 11 | Q-068 (9-27:1) | "[3] has been my intent; ... I want to trust the script not to break my setup" | :1665 "[3] resume", dormant until trust exists | trust work filed as Q-075 (ffb5f0d), delivered 4ab9a51 (2026-10-14), Q-146 built | acted on |
| 12 | Q-072 (9-27:10) | "between [1] and [2]"; canon stays compact; "a script ... for converting a commit ... to a canon instance", proposals need "heuristic filtering rather than a simple trigger" | :1744, all three points paraphrased; Q-079 filed | design e7ea11b (2026-11-05), Q-256, `scripts/canon-instance.py` merged 1d9d01b (2026-11-11); no standing trigger | acted on, late (about 45 days to the build) |
| 13 | Q-082 (9-28:18) | test result, then a question back: "running without the hook is not trivial ... should require a re-bless?" | :1949-1951 (183202e) answers it: the replacement test needs no re-bless | owner ran it the same day; final answer 60d87bd | acted on |
| 14 | Q-084 (9-30:1) | numbered results; note: "I updated git to 2.55.0; the WSL apt had an old version" | `docs/working/history-terminal-entries-2026-11-18.md:122` (84ec30f), every result and the note | Q-090's trigger fired; entry kept open for step 1b as its closure asked | acted on (the git note was informational) |
| 15 | Q-117 (10-12:3) | not run: a branch-image install "will block verification constantly ... We need a different process for validating ... without blocking use of the harness" | :2736 "not run", quoted, with the follow-up named | roadmap item 27cedb99; divergent design 22a4bb1f cites the answer as a hard line; `cc-verify` built (6870e947) | acted on |
| 16 | Q-119 (10-12:13) | "I think [1] is correct; ... refusing to open it seems like the correct default" | :2818 "[1] keep the split", quoted | [1] was the interim; nothing to do | acted on |
| 17 | Q-139 (10-12:19) | rewrite request: "please update the question to clarify the threat models clearly" | entry rewritten in place, :3024 "Rewritten 2026-10-12 on your note" | owner answered the rewrite [1] on 2026-10-15 (b3aeef9a) | acted on |
| 18 | Q-149 (10-16:38) | end state: "migrating away from symlinks fully and separating working repo files from referenced image files"; "[2] is a better interim" | :3663 "[2]", the end state paraphrased | [2] given in session on 10-17 and applied by the owner (7462eefc), prose and test aligned in ddecca52; the end state is prose in `docs/dev-cycle.md:57-59` only (H1's exception in `docs/constraints.md` records the interim), with no roadmap item or brief | **recorded but not acted on** (the end state) |
| 19 | Q-165 (10-16:11) | "[1], recalling that the verify tool needs to take the config it verifies as an argument" | :4103, quoted | brief `briefs/closed/2026-10-20-cc-verify-host-tool.md` made the note an acceptance criterion; built | acted on |
| 20 | Q-171 (10-16:21) | "inclined toward [2]; if there are red findings that predate the unit it's more important to fix those first" | :4172 "[2], hold", quoted | the hold kept; the general rule was drafted (`constraints-draft-2026-10-19.md:206`) but is not in the skill or constraints | acted on (the case); the general rule not adopted |
| 21 | Q-176 (10-16:24) | result list: "1. denied / 2. ... / 9. allowed but error" | :4199, all nine transcribed | drove Q-177 [3] and merge 79c8a6a6 | acted on (a list read as a list, not as option 1) |
| 22 | Q-169 (10-28:9) | terminal paste: the spike REFUSED on a merge conflict | :4579 "run, refused; closed as dropped" | nothing further: branch deleted under Q-215 [2] | acted on |
| 23 | Q-327 (11-20:238) | notes on each trial: T9 "links in questions.md ... most valuable", T11 "Integrating it into the cross-project active board script would help", T12 "doesn't really address the chain of trust" | :8882 "Q-327: [2] T9 T11 T12" only; the notes went to the roadmap (dac11c74) and the briefs | `briefs/closed/2026-11-20-codify-trial-set-2.md:19-21` carries T9, T11, T12; a board brief carries T11's note (merged 8409f853) | acted on |

Totals: 22 acted on (one late), 1 recorded but not acted on, 0 lost, 0 misread. Two cases sit near the line: Q-171's general rule never left the draft, and Q-327's entry keeps only the option, its notes living in the roadmap (dac11c74) and the briefs.

## Delay

Measured from the commit that added the answers file to the commit that recorded the answer. Dev-cycle iterations started on 2026-10-02, so September cases count first-parent commits instead, up to and including the recording commit.

| Answers file (cases) | Added | Recorded | Delay | Iterations or commits between |
|---|---|---|---|---|
| 9-17-26-2 (1-3) | a61086cf0, 09-17 18:49 | same commit | 0 h | pre-cycle, 0 |
| 9-20 (4-7) | e8d5fa14e, 09-20 17:03 | 11c772bcc, 09-21 17:29 | 24.4 h | pre-cycle, 9 commits |
| 9-23, 9-23-2 (8, 9) | 063181f, 712c626 | same commits | 0 h | pre-cycle, 0 |
| 9-25 (10) | 86bb2c6, 13:32 | faf274b, 13:39 | 0.1 h | pre-cycle, 3 commits |
| 9-27 (11, 12) | b75d7d0, 13:46 | ffb5f0d, 13:47 | 0 h | pre-cycle, 1 commit |
| 9-28 (13) | 6405e43, 14:04 | 183202e, 15:23 | 1.3 h | pre-cycle, 5 commits |
| 9-30 (14) | 7b81e97, 14:01 | 84ec30f, 14:03 | 0 h | pre-cycle, 1 commit |
| 10-12 (15-17) | 34cf382f, 15:48 | 7b2a0b6f, 16:58 | 1.2 h | 0 iterations |
| 10-16 (18-21) | ca5ce2eb3, 10-16 15:38 | fdc07d4b3, 10-20 16:09 (Q-149: ddecca52, 10-18) | 96.5 h (Q-149: 44.6 h) | 7 iterations (Q-149: 4) |
| 10-28 (22) | 3fcbc89e | same commit | 0 h | 0 |
| 11-20 (23) | 7df4654d, 14:42 | dac11c74, 16:03 | 1.3 h | 3 iterations |

Where a delay cost something:

- **10-16 file, 96.5 hours, seven iterations** (2026-10-17-1846, -1912, -1948, -1956, 2026-10-20-0346, -1923, -1938; 1846, 0346 and 1923 stopped at step 0.2). The 2026-10-17 record read the file and wrote "answered only in the answers file" (cycle-2026-10-17.md:25, :43) without recording it. The roadmap at f4a31b9a (:24-27) held "Verify a branch without installing it" in Now, with "Next: the `cc-verify` unit, once Q-165 is answered", while iteration 1956 ran with "briefs: none; queue 0/3 (all three briefs are ready and wait on Q-195, Q-197, Q-198). Every Now item waits on an open entry" (:120), and 1938 with "briefs: none (every Now item waits on an open entry); queue 0/3" (cycle-2026-10-20.md:18). The brief went out 49 minutes after recording (d9cd869a). The Now section also held the built Q-092 branch, whose "Merge waits on ... (Q-176, Q-177)" (f4a31b9a :20-23); Q-177 stayed deferred while Q-176's results sat in the answers file without its `seen.log` and version lines (:12), was answered [3] in the recording session, and Q-092 merged as 79c8a6a6 and dfc78e9ab, eight minutes after the recording. Q-168's landing waited on Q-171 too, but Q-171's answer was to hold it, so nothing was lost there. Cost: the cc-verify Now item and the Q-092 merge each waited about four days; at least one iteration (1938) ran with a free slot and nothing to brief, though 1912 and 1948 did dispatch other loops and 1956's queue also waited on three other entries. **This delay was not caused by the bare lines.** The file's same-line answers (Q-150 `[1]`, Q-151 `[1]`, Q-166 `[2]`) waited just as long and were recorded in the same commit, fdc07d4b3, which says "follow-ups are left to the dev cycle, per the user ('record only')". The gap was that in October the cycle did not read answers files (`--check-answer` read the entries as open, cycle-2026-10-17.md:12; the gate began reading answers files under Q-345, opened 2026-11-20), and the session that took the file in, 34 minutes after it landed, recorded only the entries bearing on a release (16119f81, including the bare Q-156 and Q-162) and left the rest "for the next cycle".
- **11-20 file, 1.3 hours, three iterations.** The iteration-2317 final message gave its readings of the three bare answers, and the owner had to say "record the answers file" (cycle-2026-11-20.md:761) before they were recorded. This is the delay the owner described: a reading offered back before it counted. Iterations 2317 and 2338 ran with free slots and three merge entries waiting (cycle-2026-11-20.md:671, :710), but on other items: no slot or merge waited on these three answers.
- Elsewhere: no re-ask came from the cycle's handling. The re-asks in the sample (Q-012, Q-035's reopen condition as Q-048, Q-059 as Q-063, and Q-139's rewrite) came from the entry's framing or the owner's own request. Outside the 10-16 file, no recording delay held a merge (Q-117's and Q-050's answers held merges by their content, recorded within about an hour).

## What the sample shows

When the owner put the answer on the lines below a bare `Q-NNN:`, the cycle recorded the note in all 23 sampled cases (22 in the entry's record; Q-327's notes went to the roadmap and its codifying brief instead) and followed it in 22 of 23, including the four that asked something back (Q-012, Q-024, Q-059, Q-082), which got a direct answer, a checked condition or a re-ask; none was lost or misread, and the one that fell short is Q-149's end-state goal, recorded as prose with no roadmap item. The only costly delay (four days in October, holding a Now item and a built merge) came from the cycle not reading answers files then, not from the bare-line form. No sampled case falls under today's rule, where the gate reads answers files and reads a bare line as prose (the one tracked file since Q-345, 11-23, has no bare line), so the "one iteration later" cost is so far only approximated, by the 11-20 case at 1.3 hours.

## Plan and verification

This branch adds this doc and, in its last change, sets the brief's Status to done. Checks: `scripts/hermeticity-lint --root .` and the health check on the branch; pr-prep's failure-pattern advisory (Step 0) and its review-fix loop over this doc's claims.

## Review record

Review artifacts stay in the session scratchpad (`docs/reviews/` is outside this brief's Paths); the results are recorded here. Each pass was a code-review run with only its fact-check stage: security, performance and api-consistency were skipped on every pass because the diff is one markdown file with no code, config, test or API surface, and no contextual critic's trigger matched.

- Pass 1 (loop pass, k=1 opus fact-check, full branch at e0485b5b): 27 claims; 5 Incorrect, 4 Mostly accurate, 1 Unverifiable. Fixed in 8845468b: the sample paragraph now states the judgment pick and lists all 33 left-out lines (the first draft called them pastes or bare options, though about half carry owner prose; the fact-check read six of those and found each note recorded); 12 of 16 files, not 14; iteration 2026-10-17-1846 added (7 and 4, not 6 and 3); the 11-20 cost line narrowed to these answers; Q-139's cite, Q-149's end-state location, Q-038's leftover references and the commit-count definition. The brief-Status claim holds only with the last commit.
- Pass 2 (loop pass, k=1 opus, delta e0485b5b..8845468b): 17 claims; 0 Incorrect, 2 Mostly accurate (Q-012 in 9-18 missing from the paste list; 0346 also stopped at step 0.2), 2 Unverifiable (the brief-Status commit, not yet made; the subagent split, session state). Both ambers fixed in the next commit, with the 9-30 row's commit count.
- Final confirming pass (k=3 opus replicates, full branch at a9dac2b3), merged most-severe-wins: 3 Incorrect, all wording about evidence, none changing a verdict count: row 7 (Q-041) quoted "[1]" as the owner's although the option was inferred, as for Q-022 (two replicates); "No merge was waiting on any sampled answer" was false, since the built Q-092 merge waited on Q-176 in the delayed 10-16 batch (all three); and the summary said every note sat in the answer line, which Q-327's does not (one). Ambers: the 1.35-hour delay rounds to 1.3; iteration 1923 also stopped at step 0.2; "idle slot" overstated (1912 and 1948 dispatched other loops); 16119f81 recorded part of the 10-16 file within 34 minutes; Q-327's notes are in the roadmap, not the cycle record; Q-149 [2] was applied by the owner (7462eefc); pastes are a third of the sample frame, not half; the re-asks, the four question-backs and the gate's bare-line rule needed naming. All fixed in the next commit.
- Delta pass (k=1 opus, a9dac2b3..786b0835): 1 Incorrect, the summary's "recorded in 22 of 23", which the table contradicts (all 23 are recorded; Q-149 fell short on acting, not recording). Mostly accurate: the cycle-2026-10-20 cite is :18; Q-176's results were present but not countable; Q-092 merged as two commits; the re-ask list missed Q-035 as Q-048; "no sampled answer held a merge" narrowed to recording delay. All fixed in the next commit; no further pass, so this fix commit stands on the delta pass's verdicts.

## For the dev cycle

No unit is needed for the bare-line form itself: the sample supports Q-415 [1] (keep the gate as is).

Draft roadmap items (not filed here; the cycle decides):

- **Track Q-149's end state (Ideas or Next).** The owner named a goal, not only an interim: move off symlinks and keep working repo files apart from the files the image references. It is prose in `docs/dev-cycle.md:57-59`; H1 in `docs/constraints.md` records only the interim ("Known interim exception (Q-149 [2])"); no roadmap item or brief carries it. A research pass would list which paths the exception still covers and what retiring it takes. Evidence: answers-10-16-26.txt:39-40, archive :3663.
- **Q-171's general rule (Ideas, optional).** "If there are red findings that predate the unit it's more important to fix those first than it is to land new work" was drafted for the dev-cycle skill's pick order (`docs/working/constraints-draft-2026-10-19.md:206`) and never adopted. The cycle can file it as an idea or close it as covered by the case itself; it is the owner's general principle, so dropping it should say so.

Not a work item: Q-327's archived entry keeps only `[2] T9 T11 T12`, its notes living in the roadmap (dac11c74) and the codifying brief. Every note was acted on, so nothing was lost; the archive alone does not show them.
