# Research: four owner-facing fixes in the dev-cycle skill, with three one-sentence riders

- **Goal**: Change `skills/dev-cycle/SKILL.md` in four small places so the owner stops learning four things late (a merge refused for files in the main checkout, how a unit was reviewed, what waits for a release, small Ideas passed over when their unit comes), and carry three one-sentence riders to the same file, with no new stop and no new judgment entry.
- **Problem framing**: Each of the four things is already known to the cycle at the moment it happens, but the only place it is written is the final message or a record line, which the owner often does not read. Considered and discarded: the owner should read final messages (their feedback of 2026-11-20 says they often do not, and constraint S10 of `docs/constraints.md` spends the user's attention last and rules out "safety that depends on the user remembering a flag"; a message they must remember to open is the same dependence).
- **Project state**: Adds 96 lines to the skill and one bats case, after the owner's answer to the merge entry Q-380 sent the branch back to take item 1's mechanism out (figures under "Dispatch 3") · the fourth unit ranked by the Ideas audit (`docs/working/research-2026-11-25-roadmap-ideas-audit.md`, "For the dev cycle", list 3) · not blocked (cite: docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md)
- **Task status**: complete (dispatch 3: item 1 is one sentence, as the owner's answer to Q-380 asked; implemented and tested; the one confirming review pass the answer asked for ran and was not clean; its one red and eighteen ambers are closed in a fix commit that the suite, mutation checks and the fix-drift check covered and no review pass has read: see "Review pass 4")

Brief: `docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md` at 4e006c48 · Branch: `feat/dev-cycle-owner-facing-fixes` (dispatched at 4e006c48) · Date: 2026-11-25

**How to read this doc after dispatch 3 (2026-11-26).** The first two dispatches built item 1 as a tested mechanism in the skill's text: a read-only listing call, a move-aside paste and an entry with the slug `main-checkout-files`. The owner's answer to the merge entry Q-380 (`[3]`, changes needed) took that mechanism out and left one sentence in its place (the sentence keeps the slug's name, three words, so a later iteration can find the entry: Design choice 5's revision). Everything this doc says about the listing call, the paste and that entry (parts of "What exists" and "Invariants", Design choices 2 and 4, the plan's test table, "What was built", the three review sections) is the record of what was built and reviewed before that answer. None of it is on the branch now. The section "Dispatch 3" says what is, and "For the dev cycle", "Rollback" and "Gotchas" are written for the branch as it stands.

## What exists

- `skills/dev-cycle/SKILL.md` is 1154 lines of prose the orchestrator follows; it is gate code (`GATE_CODE` in `scripts/lib/dev-cycle-read.sh`), so this unit lands through a `merge-gate-` entry and is live at the next image release. [observed]
- **Step 7 (Collect)** runs `build-loop.sh --merge` for a ready self-merge brief and `--merge --approved Q-NNN` for an answered merge entry. Both end in the gate's `land()` (`scripts/build-loop.sh:1783`), which refuses when the worktree that has the default branch checked out is in the way. Its refusal lines for that worktree's own files are exactly three [observed, `scripts/build-loop.sh:1834-1845`; the first two are pinned by `test/scripts/build-loop-merge.bats:131-136`, the third at `:169-170`]:
  - `… has a tracked change, or git status failed or warned there` (names no path);
  - `… holds an untracked or ignored PATH, a path the merge adds` (names **one** path: the loop returns at the first hit, in the unordered order of an associative array);
  - `… holds PATH, where the merge adds a directory` (one path).
  PATH is printed by `showpath`, which prints `?` for any path holding a character outside letters, digits and `. _ - /`. After a `--merge` refusal of an ok verdict the gate prints one `path BRIEF S PATH` line per changed path (S is `A`, `M`, `D` or `T`). [observed, header lines 411-420]
- The skill's present rule for those refusals: self-merge, "Any other refusal (no identity, MAIN_WT's state, a moved main, a failed read) is the environment's, not the loop's: recorded, named in the final message, and tried again next iteration"; approved merge, "MAIN_WT's state, no identity or a moved main is retried next iteration and named in the final message, the ID left off `Applied:`". Nothing files an entry. [observed]
- **`--land-cycle` uses the same `land()`** (`scripts/build-loop.sh:2770`, `land cycle`). So every state of that worktree that refuses a merge also refuses the iteration's own land, except the two `holds …` lines, which depend on the paths the merge adds (a cycle land adds a record or a brief, which the owner's untracked files do not sit on). Step 9.4 already says a land refused for tracked edits or a merge under way is a stop. [observed]
- **Rubric lines**: `--check` and `--merge` print advisory `rubric BRIEF: WHAT` lines last (`scripts/lib/rubric-check.sh`): `clean PATH: R red and A amber rows, none open`, `open PATH ID TIER: STATUS`, `stale PATH: …`, `unread PATH[ line N]: WHY`, `superseded OLD by NEW (not read)`, or one `none: WHY`, whose three forms are "changes no path", "changes N paths outside docs/ and adds or changes no code-review rubric under docs/reviews/" and "changes only docs/, so no rubric is needed" (`rubric-check.sh:243-245`). The skill has a merge entry quote them and a self-merge's record quote them under the `merged` line; no line says in plain words what they amount to. [observed]
- **Step 0.1's release entry** (`image-lag`, a `you: terminal` entry) is "written whole each iteration from C, M and THE LOG, never from the old entry's text", in a fixed order ending in the one paste. It is closed by the cycle when the image holds main's gate code, by exactly two lines (`**Status:** ANSWERED` and `Q-NNN: met — …`), which is all `--cycle-diff` takes on that slug. Nothing tells step 0.1 to read `docs/working/watching.md`. [observed]
- **Watch Q-167** (`docs/working/watching.md:93`, route `deferred`) waits for "the next release whose install re-blesses" and says the release entry "then adds one line asking the owner to paste" three lines. Its own notes record installs on 2026-11-19 and 2026-11-20 that came back without them. [observed]
- **`docs/working/watching.md`** holds watches in the questions grammar: open ones under `## Open`, closed ones under `## Closed`; `questions.sh check` refuses an OPEN watch below `## Closed` and an ANSWERED one above it (`scripts/questions.sh:460-464`), and `--cycle-diff` refuses a watch's heading dropped. An entry's body lines are free text. [observed]
- **Step 8 (Build briefs)** writes a brief from a Now or Next item. A hold "that names another unit the item rides with" expires after two cycle records; that rule is about Now and Next items. No step reads Ideas for riders. [observed]
- **Step 6** moves a done or dropped brief with `git mv` to `briefs/closed/`; step 7 later appends `Applied:` items to briefs; step 9.1 stages "by name only the cycle's own files". [observed]
- **The Rules' value rule**: "Pass a value to any check only if it uses letters, digits, `.`, `_`, `-`, `/`, `*` and `?` and nothing else, in single quotes", and "Every mode takes many arguments: batch a step's values into one call per mode". No form is given for a long list. [observed]
- **The Wait paragraph** names "a 1800 s fallback wakeup" when a loop is running and does not say what the iteration does when the wakeup fires and every loop still runs. [observed]

## Invariants

- **No fingerprinted shape changes.** `scripts/lib/migrations.sh` fingerprints, from the skill: step 6's first ```` ```markdown ```` block (the roadmap template), step 8 from the line starting ``For each, write `docs/working/briefs/`` through "line a loop's merge changes." (the brief's lines), and step 9's record template (`migrations.sh:97-105`). A change inside any of them fails `test/scripts/convention-migrations.bats` until a `mig` line is added; the brief forbids that. Every edit here sits outside those three regions. [observed]
- **Pinned lines stay.** `test/scripts/build-loop-orchestrator.bats` pins about 150 phrases of the skill by section (`sect '### 7. Collect'` and others), among them "A `merged` line moved main. After this step's last one, run step 0.1's image check again", the release paste as the only line matching ``^   `sh -c '[^']*'`$``, the d6 line as the only whole line of its form, and exactly two occurrences of `--force`. `test/questions-doc.bats:868` pins "**Final message**, then wait. Gloss every reference in it". [observed]
- **The cycle never writes in MAIN_WT.** Step 0.1: "the main worktree … which the cycle reads but never commits in"; Q-368's entry: "The cycle never deletes or moves your untracked files". [observed]
- **Only the owner closes a `you:` entry** (`--cycle-diff`; the `image-lag` and `image-off-main-*` slugs are the one exception, `scripts/build-loop.sh:2363`). A new entry's body may be rewritten each iteration; its heading, `**Needs:**` and answer lines may not change. [observed]
- **A brief's `Asked:` line** takes only IDs whose entry's slug is `WORDS-STEM-N` (`scripts/build-loop.sh:2655`). Item 1's entry is not a brief's question, so it goes on no `Asked:` line. [observed]
- **Untrusted text is never re-parsed by a shell** (repo `CLAUDE.md`, Code). A path the gate printed is data.

## Prior art

- **Q-368** (`docs/working/questions-archive.md:10197`), the entry an iteration wrote by hand for this case on 2026-11-23: one `mv` of the folder to `/workspace/.worktrees/fact-check-output-2026-11-23`, "which git ignores", answered `done`. Its shape (question, `**If you say no:**`, what the paste does, one block, send-back, interim) is the model for item 1. Its paste named a path inside the command text, which the brief now rules out, and moved a whole folder, tracked files included had there been any.
- **The release paste** (step 0.1) and its three failures (FP-179 below): one line, the whole of it one quoted word, tested under bash, sh and zsh and with a break before every word.
- **`migrate-ID`** (step 1b): a `you: terminal` entry found by its slug, whose one paste collects every remedy, and "An open `migrate-ID` entry whose IDs a checked section 7b no longer lists has been run: the record and the final message say so, for the owner to answer it". Item 1's entry follows both habits.
- **`image-lag`**: "an open one has its body rewritten". Same for item 1.
- **Decision 040's three homes** (the Rules): a watch is "a condition or event the cycle waits on, route `trigger` or `deferred`". A thing waiting for the next release is that.

## Design choice 1: where the list of things waiting for a release lives (divergent design)

Prior pruning grep: no matches found for [release entry, watching, rides with, terminal entry, paste] in `docs/decisions/*.md` "Pruned candidates" sections.

### Candidates

1. Do nothing: the release entry carries whatever the iteration that writes it remembers.
2. The release entry itself (`image-lag` in `questions.md`): asks are appended to it and kept across rewrites.
3. `docs/working/watching.md`, by a line shape: each open watch that waits for a release carries one line `- **At the next release:** ASK`; the list is every such line above `## Closed`.
4. `docs/working/watching.md`, one standing watch (slug `next-release`) whose body is the list.
5. The roadmap: one Now item `Agent: carry at the next release`, its body the list.
6. The roadmap: a new `## At the next release` section.
7. A new file, `docs/working/next-release.md`.
8. A fixed list in the skill's step 0.1.
9. A `you: terminal` entry per ask, filed at once and left open until a release runs.
10. The cycle record: a `### Waiting for a release` section each iteration copies forward.
11. A digest section: `dev-cycle.sh` prints the watches whose condition names a release. (Ideal if effort were free.)
12. A commit trailer `At-release: ASK` on the merge that needs it; step 0.1 reads the trailers in THE LOG.
13. A line in `docs/dev-cycle.md`, kept by the owner.

Health check: candidates 3 and 4 share a file but differ in who owns an ask's text; 5, 6 and 10 put it in other files the cycle owns; 9 and 13 move the work to the owner (naive on purpose); 11 and 12 move it into code. No lens is missing.

### Constraints

- **C1 (hard, the brief's motive).** The list exists while no release entry is open and outlives an entry's close. success: with no open `image-lag` entry, an ask added to the list is on main, and is still there after the next entry is filed and closed.
- **C2 (hard, the brief).** No change to a shape a migration follows. success: `bash scripts/lib/migrations.sh check` passes with no new `mig` line.
- **C3 (hard, the brief).** The skill's text alone. success: the branch's diff against main names no path under `scripts/`.
- **C4 (hard, the brief's criterion 7).** No new stop, no new `you: judgment` entry, no new entry but item 1's. success: the text added for item 3 files no entry.
- **C5 (hard).** The cycle can write and land the list. success: its file is one `--cycle-diff` lets the cycle change (the questions files, `watching.md`, the roadmap, a `.md` under `docs/`), and not one it refuses (`docs/dev-cycle.md`, gate code).
- **repo S3 (soft).** Reuse the existing mechanism; one source of truth per ask; a new file last.
- **repo S2 (soft).** Few lines of skill text; no new dispatch.
- **repo S4 (soft).** Found mechanically, by a fixed string.
- **repo S10 (soft).** No new chore for the owner.
- **C6 (soft).** Steps 3 and 6 do not churn on it every iteration.
- **C7 (soft).** Readable in a light pass, which skips step 3.

### Match and prune

| # | C1 | C2 | C3 | C4 | C5 | S3 | S2 | S4 | S10 | C6 | C7 | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | ⚠ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✗ | ✓ | ✓ | ✓ | pruned: C1 (the two signals) |
| 2 | ⚠ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | pruned: C1 (no entry is open between releases, and its close takes two lines only) |
| 3 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | survives |
| 4 | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | ~ | ✓ | survives |
| 5 | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ~ | ✓ | ✗ | ✓ | survives |
| 6 | ✓ | ⚠ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | ✓ | pruned: C2 (the roadmap template is fingerprinted) |
| 7 | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ~ | ✓ | ✓ | ✓ | ✓ | survives (last resort) |
| 8 | ✓ | ✓ | ✓ | ✓ | ⚠ | ✗ | ✗ | ✓ | ✓ | ✓ | ✓ | pruned: C5 (the skill is gate code the cycle cannot edit) |
| 9 | ✓ | ✓ | ✓ | ⚠ | ✓ | ~ | ✓ | ✓ | ✗ | ✓ | ✓ | pruned: C4, and the owner moved Q-167 out of exactly this shape on 2026-11-18 |
| 10 | ~ | ⚠ | ✓ | ✓ | ✓ | ✗ | ✓ | ~ | ✓ | ✗ | ✓ | pruned: C2 (the record template) |
| 11 | ✓ | ✓ | ⚠ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | pruned: C3 |
| 12 | ~ | ✓ | ⚠ | ✓ | ✓ | ~ | ~ | ✓ | ✓ | ✓ | ✓ | pruned: C3 (the loop prompt is in `scripts/build-loop.sh`), and Q-167 follows no commit in THE LOG |
| 13 | ✓ | ✓ | ✓ | ✓ | ⚠ | ✗ | ✓ | ~ | ⚠ | ✓ | ✓ | pruned: C5 and S10 |

### Tradeoff matrix

| Approach | Effort | Risk | Coverage | Key downside |
|---|---|---|---|---|
| 3 line shape in each watch | 6 lines of skill text | low | 5/5 hard, 6/6 soft | The list is assembled by a string search, not read as one block in the file |
| 4 one standing watch | 6 lines, plus an entry that never closes | low to medium | 5/5 hard, 4/6 soft | Q-167's ask is stated twice (its own watch and the list), or the list only points at it; a watch that never closes is a new kind of watch for step 3 to check every cycle |
| 5 a Now agent item | 5 lines | medium | 5/5 hard, 3/6 soft | Step 3 treats an agent item older than the last record as stale and acts on it each cycle; section 5 lists it as an item no entry names |
| 7 a new file | 8 lines | low | 5/5 hard, 4/6 soft | A fourth home beside decision 040's three |

Falsifiable hypotheses:

- 3: If chosen, the next two release entries each carry watch Q-167's ask under `**Also at this release:**`, and no ask is found later to have been dropped at a close; counter-evidence would be a release entry written with an open watch holding the line and no such heading, or a watch closed with its ask unanswered.
- 4: If chosen, the standing watch's list matches the asks in the other watches at every release; counter-evidence would be the two disagreeing once.
- 5: If chosen, the item is never moved or acted on by steps 3 and 6 between releases; counter-evidence would be one `6.` line naming it as unheld.
- 7: If chosen, the file is read at every release and at no other time; counter-evidence would be a watch whose ask is in its entry and not in the file.

Stress tests:

- *Invert the thesis* (for 4): the Idea's title asks for "a list of their own", and one block is easier to read than a search. What survives: the owner reads the list in the release entry, where option 3 also writes it as one block under one heading; `watching.md` is the agents' file ("Watches the agents own and close"). The single block in the file helps only the cycle, for whom one `grep` is no harder.
- *Boring alternative*: a sentence in step 0.1 saying "read the watches and carry what waits for a release", with no line shape. That is what Q-167's own Condition line already said, and three installs missed it: a rule the cycle applies by reading thirteen watches for intent is the judgment S4 asks to replace with a fixed string.
- *Failure-driven* (for 3): a watch closed while its line still stands would keep asking. Guard: the list is the lines above `## Closed`, and `questions.sh check` already refuses a closed watch above that heading and an open one below it. An ask written in a watch without the line shape is missed as today: the rule says where to write it at the moment it is deferred, and step 0.1 names the shape.

### Decision

```
┌─ DECISION: where the list of things waiting for the next release lives ─┐
│ 4 candidates survived step-3 pruning · scored on the step-4 axes        │
└──────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                    effort      risk     coverage      key downside
  ───  ──────────────────────────  ──────────  ───────  ────────────  ─────────────────────────────
   3 ★ line shape in each watch    ● 6 lines   ● low    ● 5/5 hard    ● found by search, not one block
   4   one standing watch          ● 6 lines   ◐ med    ● 5/5 hard    ◐ an ask stated twice; never closes
   7   a new file                  ◐ 8 lines   ● low    ● 5/5 hard    ◐ a fourth home (S3)
   5   a Now agent item            ● 5 lines   ◐ med    ● 5/5 hard    ○ steps 3 and 6 act on it each cycle

╭─ [3] line shape in each watch   ★ recommended ───────────────────────────╮
│ effort    6 lines of skill text          risk   low                      │
│ coverage  5/5 hard · 6/6 soft                                            │
│ hypothesis  If chosen, the next two release entries each carry watch     │
│             Q-167's ask under "Also at this release", and no ask is      │
│             dropped at a close; counter-evidence = a release entry with  │
│             an open watch holding the line and no such heading.          │
│ stress-tests applied                                                     │
│   · Invert the thesis → the owner's one block is the release entry      │
│   · Boring alternative → a rule with no fixed string is Q-167 today     │
│   · Failure-driven → a closed watch's line: guarded by "## Closed"      │
│ key downside  the list in the file is a search result (mitig.: the      │
│               release entry shows it as one block)                       │
╰──────────────────────────────────────────────────────────────────────────╯

▶ recommend [3] line shape in each watch · confidence 85% · runner-up [4], axis = one source of truth per ask vs one block in the file
```

**Path A.** The list lives in `docs/working/watching.md` as a line shape: `- **At the next release:** ASK` in an open watch. Why: it is the home decision 040 already gives to "an event the cycle waits on"; each ask stays in the watch that holds its closing criterion, so nothing is stated twice (S3); it exists whether or not a release entry is open (C1); and step 0.1 finds it with a fixed string (S4). The repo's stated preference on the axis of disagreement is S3's "one source of truth per rule or grammar, never restated".

See alternatives considered → Pruned candidates below.

**Pruned candidates and why.** Each entry is `[candidate]: reason`. `[1]`: the two dated signals. `[2]`: no entry is open between releases, and its close takes two lines only. `[4]`: restates an ask its own watch holds, and never closes. `[5]`: steps 3 and 6 act on a Now agent item every cycle. `[6]`: the roadmap template is fingerprinted. `[7]`: a fourth home, last resort under S3, not needed. `[8]`: the skill is gate code. `[9]`: new owner entries; the owner moved Q-167 out of that shape. `[10]`: the record template is fingerprinted. `[11]`, `[12]`: need script changes. `[13]`: the owner's file and the owner's chore. Prior pruning grep: no matches found.

**Consequences.** Easier: adding an ask is one line in a watch, with an ID and a closing criterion. Harder: an ask with no watch needs one filed (a `deferred` watch: one `questions.sh next-id`).

**Revisit triggers.** A release entry is written while an open watch holds the line and the entry lacks the heading. More than five asks ride one release entry (the list then wants an order). `watching.md` gains a second kind of standing line, so that a section would pay for a migration.

## Design choice 2: what item 1's paste does, and how the paths reach it (divergent design)

**Not built** (dispatch 3, the owner's answer to Q-380). The paste this section chose was written, reviewed three times and then taken out. The section stays as the starting record for the unit that builds it as a tested script ("For the dev cycle", Idea 1).

Prior pruning grep: no matches found (as above).

### Candidates

0. As Q-368 did by hand: one `mv FOLDER DEST` with the path written into the command.
1. Do nothing: retry each iteration, named in the final message.
2. A paste that only shows the files (`git status --short --ignored -- PATHS`); the owner then acts.
3. Move each named file aside to a dated folder under `.worktrees/` (which git ignores), keeping its relative path; a static `sh -c` body, the paths as one argument.
4. Rename each in place: `PATH` to `PATH.held-DATE`.
5. `git stash push --include-untracked -- PATHS`.
6. Compare each with the branch's copy, delete it when identical, else move it aside.
7. `git add` and commit the owner's files on main, so the merge is an ordinary one.
8. `git clean -f -- PATHS`. (Wrong on purpose.)
9. Move them to a folder outside the repository (`$TMPDIR` or the home directory).
10. Change the gate to move the branch without touching the checkout.
11. The cycle moves the files itself.
12. A paste that takes no path: it lists the added paths itself (`git diff --name-only -z --diff-filter=A M TIP`) and moves those that exist.
13. As 3, with the paths one per line in a quoted heredoc.
14. Send the branch back to its loop to rename the files it adds.

Health check: 3, 4, 9 and 13 are one family (move it somewhere); 2 is the show-only reframe, 5 to 7 use git, 10, 11 and 14 change who acts. Covered.

### Constraints

- **P1 (hard, the brief).** Nothing destructive: no file's content is lost, overwritten or deleted. success: a bats case in which, after the paste, every fixture file's bytes are at their old path or under the holding folder, and a second run changes nothing.
- **P2 (hard, the brief and the repo's code rule).** A path is data: its own argument or a quoted heredoc, never text a shell parses. success: a bats case whose list holds `$(…)`, a backtick, `;` and a quote, after which no marker file exists.
- **P3 (hard, the brief).** One copy-pasteable block that names the paths the gate printed.
- **P4 (hard, the brief and the skill's own rule).** The skill's text alone, and the cycle writes nothing in MAIN_WT. success: the diff names no path under `scripts/`, and the text has the cycle run only a read there (`ls -d` at first; the listing call since review pass 1).
- **P5 (hard, repo H3).** The paste's behaviour is tested hermetically. success: a bats case extracts the paste from the skill and runs it under `sh`, `bash` and (where present) `zsh`.
- **repo S10 (soft).** One paste clears the refusal; little left to clean up; nothing the owner must remember.
- **FP-179 (soft).** A copy broken into lines fails closed: it moves nothing the entry did not name and runs no file it names.
- **repo S3 (soft).** Reuse: `.worktrees/` is the folder `--worktree-base` already makes and checks that git ignores, and where Q-368's folder went.
- **P6 (soft).** No git command in the paste that reads the index (the release paste's note on planted hooks and fsmonitor).
- **P7 (soft).** Short: the entry stays readable with twenty files in the way.

### Match and prune

| # | P1 | P2 | P3 | P4 | P5 | S10 | FP-179 | S3 | P6 | P7 | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | ~ | ⚠ | ✓ | ✓ | ✗ | ✓ | ~ | ✓ | ✓ | ✓ | pruned: P2 (the path is command text, written anew each time, so untestable) |
| 1 | ✓ | ✓ | ✗ | ✓ | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ | pruned: the two-day silence is the signal |
| 2 | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | ~ | ✗ | ✓ | survives (weak): the owner still has to move them by hand |
| 3 | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | survives |
| 4 | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | ~ | ✓ | ✓ | survives: but the renamed files stay in the tree, where a test's glob or `git status` picks them up |
| 5 | ~ | ✓ | ✓ | ✓ | ~ | ~ | ~ | ✗ | ✗ | ✓ | pruned: the stash stack is shared by every session and worktree, ignored files need `--all`, and popping after the merge fails on the files now tracked |
| 6 | ⚠ | ✓ | ✓ | ✓ | ~ | ✓ | ✗ | ✗ | ✗ | ✗ | pruned: P1 (it deletes) |
| 7 | ⚠ | ✓ | ~ | ✓ | ~ | ✗ | ✗ | ✗ | ✗ | ✓ | pruned: commits files the owner chose not to commit |
| 8 | ⚠ | | | | | | | | | | pruned: P1 |
| 9 | ~ | ✓ | ✓ | ✓ | ~ | ✗ | ✓ | ✗ | ✓ | ✓ | pruned: the host and the sandbox do not share `$TMPDIR` or a home, and a temp folder is cleared at reboot |
| 10 | ✓ | ✓ | – | ⚠ | | | | | | | pruned: P4 |
| 11 | ✓ | ✓ | – | ⚠ | | | | | | | pruned: P4 |
| 12 | ✓ | ✓ | ~ | ✓ | ~ | ✓ | ~ | ~ | ✗ | ✓ | survives (weak): the paste no longer shows what it will move, its list is not the gate's, and it needs git |
| 13 | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ~ | ✓ | ✓ | ~ | survives |
| 14 | ✓ | ✓ | – | ✓ | | ✗ | | ✗ | | | pruned: changes the work to step round the owner's files |

### Tradeoff matrix

| Approach | Effort | Risk | Coverage | Key downside |
|---|---|---|---|---|
| 3 move aside, one line, paths as one argument | 1 paste line, about 14 lines of prose, one bats case | low | 5/5 hard, 6/7 soft | The holding folder is left for the owner to delete |
| 13 move aside, heredoc of paths | the same, several lines | low to medium | 5/5 hard, 5/7 soft | A hard-wrapped copy splits a long path into two lines, and a fragment can name a real file or folder; a path equal to the delimiter ends the list early |
| 4 rename in place | less | medium | 5/5 hard, 4/7 soft | Leaves renamed files in the tree |
| 2 show only | least | low | 5/5 hard, 3/7 soft | Does not clear the refusal |
| 12 paste lists for itself | more | medium | 5/5 hard, 3/7 soft | The owner cannot read what it will move |

Falsifiable hypotheses:

- 3: If chosen, the next merge refused for files in the main checkout lands in the iteration after the owner runs the entry's paste once; counter-evidence would be a second entry for the same merge, or a file the owner reports lost or moved that the entry did not name.
- 13: the same, and no copy of the block is ever reported to have moved a file it did not name.
- 4: the same, and no health check or `git status` reads a renamed file.
- 2: If chosen, the owner clears the files within a day of the entry; counter-evidence would be the entry open after two days, as the retry was.
- 12: the same as 3, and the paste's own list always equals the gate's.

Stress tests:

- *Boring alternative*: candidate 0, the one-word `mv` Q-368 used. It worked once, written by hand for one folder. Written by rule it puts a gate-printed path into command text, which P2 forbids, and a per-case command cannot be tested. Candidate 3 is the smallest form that keeps the paths out of the command.
- *Failure-driven* (FP-179: a one-line paste broken into lines ran what it should have refused, three shapes in a row). With one argument per path, a break between arguments leaves a line that is only `'some/path'`, which a shell runs as a command: if the owner's file is executable, it runs. Change to candidate 3: all the paths travel in **one** argument, joined by `:` after a leading `:` (a `:` is outside the characters a listed path may hold), so a line holding only that word names a command `:a/b:c`, which no file is; and the body does nothing unless it has exactly three arguments. A break inside the quoted body or the quoted list is still inside one word.
- *Failure-driven*, second finding (made while writing the test, with the argument count already in place). A break **inside** the program, before a word that is a path (`mv --` then a new line then `"./$p" "$d/$p"`), makes the shell run that path as a command: with the count check alone, a break before one of the program's path words (`"./$p"`, `"$d/$p"`) ran the fixture's script. No arrangement of an `sh` program keeps a path out of argument position, and `$LINENO` is empty in this image's `sh` (dash), so the program cannot notice the break itself. Change to candidate 3: the paste has **two** fixed words. The first is a guard that runs the second, the program, through `eval "$0"` only when exactly three words follow and none of the four holds a control character (a new line, a carriage return or a tab); the guard itself has no word that is a path. `eval` here runs the skill's own fixed text, never a path: the paths stay in `$3`, which the program only cuts at `:` with parameter expansion (no unquoted expansion, so nothing is split or globbed by the shell).
- *Push to extreme*: a merge that adds 300 files. The gate names one file per run, so a paste built from its refusal alone would take 300 iterations and 300 entries; a paste given all 300 added paths is unreadable. Change: the cycle first lists, read-only, which of the added paths exist in the main checkout (`ls -d` at first; since review pass 1 a listing call that also finds what sits where the merge needs a directory), and the paste names only those.
- *Invert the thesis* (for 2): showing the files and letting the owner decide respects that they are the owner's. What survives: the owner does decide, by running the paste or not, and the entry says where each file goes; nothing is deleted, so the decision about the files' fate stays open after the merge lands.

### Decision

```
┌─ DECISION: what the paste for a merge refused for files in the main checkout does ─┐
│ 5 candidates survived step-3 pruning · scored on the step-4 axes                   │
└─────────────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                        effort         risk     coverage      key downside
  ───  ──────────────────────────────  ─────────────  ───────  ────────────  ──────────────────────────────────
   3 ★ move aside, one argument        ◐ paste+case   ● low    ● 5/5 hard    ◐ holding folder left (mitig.)
   13  move aside, heredoc             ◐ paste+case   ◐ med    ● 5/5 hard    ◐ a wrapped path can name a file
   4   rename in place                 ● less         ◐ med    ● 5/5 hard    ○ renamed files stay in the tree
   2   show only                       ● least        ● low    ● 5/5 hard    ○ does not clear the refusal
   12  paste lists for itself          ○ more         ◐ med    ● 5/5 hard    ○ cannot be read before it runs

╭─ [3] move aside, one argument   ★ recommended ───────────────────────────╮
│ effort    1 paste line, ~14 lines of prose, 1 bats case   risk   low     │
│ coverage  5/5 hard · 6/7 soft                                            │
│ hypothesis  If chosen, the next such merge lands in the iteration after  │
│             the owner runs the paste once; counter-evidence = a second   │
│             entry for the same merge, or a file lost or moved that the   │
│             entry did not name.                                          │
│ stress-tests applied                                                     │
│   · Boring alternative → Q-368's bare mv puts a path in command text    │
│   · Failure-driven → all paths in one ":"-joined argument; a guard word │
│     runs the program only on 3 clean arguments                           │
│   · Push to extreme → the cycle lists the files in the way first        │
│   · Invert the thesis → nothing is deleted; the owner still decides     │
│ key downside  the holding folder stays until the owner deletes it       │
│               (mitig.: the entry says so and where it is)                │
╰──────────────────────────────────────────────────────────────────────────╯

▶ recommend [3] move aside, one argument · confidence 85%
```

**Path A.** The paste is one line: `sh -c`, two fixed words (a guard, then the program it runs) and three arguments (the main checkout, the iteration's DATE-HHMM, and the files joined by `:`). It moves each named file that is there to `.worktrees/held-DATE-HHMM/` under the same relative path, prints one line per file, leaves a file that is already held, and deletes and overwrites nothing. The cycle gets the list from the gate's own `path` lines and one read-only call in the checkout the refusal is about (`ls -d` at first; the listing call since review pass 1).

See alternatives considered → Pruned candidates below.

**Pruned candidates and why.** `[0]`: path in command text; untestable. `[1]`: the signal. `[2]`: does not clear the refusal. `[4]`: renamed files stay in the tree. `[5]`: shared stash stack; pop fails after the merge. `[6]`, `[8]`: delete. `[7]`: commits the owner's files. `[9]`: no folder shared by host and sandbox that survives a reboot. `[10]`, `[11]`: outside the skill's text, or the cycle writing in MAIN_WT. `[12]`: unreadable before it runs; needs git. `[13]`: a hard-wrapped path fragment can name a real file; delimiter collision. `[14]`: changes the work. Prior pruning grep: no matches found.

**Stress-test mitigations.** How to read: *Failure-driven* mitigation — replaced one argument per path with one `:`-joined argument and an exact argument count, after the move showed a broken copy could run a named file; then put the program behind a guard word that refuses any control character, after the test showed a break inside the program still ran one. How to read: *Push to extreme* mitigation — added the cycle's read-only `ls -d` so the paste names only files in the way.

**Consequences.** Easier: the owner clears every file in the way with one paste, and can read which. Harder: a folder under `.worktrees/` is left for them to delete or move back; a path the gate prints as `?` cannot be put in the paste, and the entry then says how to see it.

**Revisit triggers.** A second entry is filed for one merge after its paste ran. The owner reports a held folder they did not expect, or three such folders left under `.worktrees/`. A copy of the paste is reported to have moved or run something the entry did not name.

**What item 1 leaves out, and why** (the brief: "untracked or modified files there"). A merge refused for a **modified tracked file** (`has a tracked change, or git status failed or warned there`) gets no entry: `--land-cycle` runs the same `land()`, so the iteration's own land is refused for the same state and the iteration is a stop, which lands no record and no entry. Nothing the skill's text files could reach main while that state holds; the stop's final message is the only channel there is today. Reaching the owner in that case needs something outside the skill (a land that can run past a dirty checkout, or a notification), which is the gate's scripts and out of this brief's scope. The same holds for a checkout in the middle of a merge or rebase. This was said in the skill in one sentence at d6a45169 (it went with the paragraph in dispatch 3; the one sentence there now names only the two refusals for a file in the way), and under "For the dev cycle" below.

## Design choice 3: what "a few lines" means for a rider (divergent design)

Prior pruning grep: no matches found (as above).

### Candidates

1. No definition: the cycle judges.
2. A number on the diff: at most ten changed lines.
3. The Idea's own words: its text calls the change one sentence, clause, line, field or table row.
4. A structural test: no new file, no choice to make, no host step, every path inside the brief's.
5. A word count of the Idea.
6. The marker alone: any Idea that says it rides is attached, whatever its size.
7. A combination: found by its own words (6), sized by its own words (3), bounded by structure (4), and capped in the criterion the loop reads (2).
8. A subagent estimates the diff.
9. No riders: each small Idea gets its own brief.
10. Everything in Ideas that touches the brief's paths rides.

Health check: 2, 3 and 5 measure size by different rulers; 4 bounds kind; 6 and 10 drop the size test (naive); 8 and 9 change who decides or whether to ride at all. Covered.

### Constraints

- **R1 (hard, the brief).** The next cycle can apply it from text it has. success: the rule's tests are each a phrase quoted from the Idea or a comparison of paths, so two cycles reading the same Idea give the same answer.
- **R2 (hard, the brief).** A rider is inside the brief's `Paths:` (a review brief: its stated scope). success: the rule compares the path the Idea names with the brief's.
- **R3 (hard, criterion 7).** No owner call and no new entry.
- **repo S2 (soft).** No new dispatch.
- **repo S8 (soft).** The unit stays small.
- **R4 (soft).** A rider that turns out larger than it said does not grow the unit.
- **R5 (soft).** A rider left out is seen, not lost again.

### Match and prune

| # | R1 | R2 | R3 | S2 | S8 | R4 | R5 | Verdict |
|---|---|---|---|---|---|---|---|---|
| 1 | ⚠ | ~ | ✓ | ✓ | ~ | ✗ | ✗ | pruned: R1 |
| 2 | ⚠ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | pruned alone: no diff exists when the brief is written; kept as the cap inside 7 |
| 3 | ✓ | ~ | ✓ | ✓ | ✓ | ~ | ~ | survives |
| 4 | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ~ | survives |
| 5 | ✓ | ✗ | ✓ | ✓ | ✗ | ✗ | ✗ | pruned: an Idea's length says little about its change (the size-cap Idea is long and changes one sentence) |
| 6 | ✓ | ~ | ✓ | ✓ | ✗ | ✗ | ✓ | survives (weak) |
| 7 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | survives |
| 8 | ~ | ✓ | ✓ | ⚠ | ✓ | ~ | ~ | pruned: a dispatch per brief (S2), and an estimate is a judgment |
| 9 | ✓ | ✓ | ✓ | ✗ | ✓ | ✓ | ✓ | pruned: a slot, a loop and a merge entry per sentence is the cost riders exist to avoid |
| 10 | ~ | ✓ | ✓ | ✓ | ⚠ | ✗ | ✓ | pruned: S8 |

### Tradeoff matrix

| Approach | Effort | Risk | Coverage | Key downside |
|---|---|---|---|---|
| 7 words, structure and a cap | 7 lines of skill text | low | 3/3 hard, 4/4 soft | An Idea that rides but names no size is left until someone words it |
| 3 the Idea's words alone | 4 lines | medium | 3/3 hard, 2/4 soft | Nothing stops a "one sentence" that needs a new test file |
| 4 structure alone | 4 lines | medium | 3/3 hard, 1/4 soft | A large change in one file passes |
| 6 the marker alone | 2 lines | high | 3/3 hard, 1/4 soft | A rider of any size joins the unit |

Falsifiable hypotheses:

- 7: If chosen, each of the next three briefs whose paths an Idea says it rides with either carries that Idea as a criterion or names it on its `8.` line with the reason; counter-evidence would be a rider found passed over, as the audit found five.
- 3: the same, and no rider grows its unit past pr-prep's size line.
- 4: the same, and no rider is larger than ten changed lines.
- 6: the same, and no unit is split in review because of a rider.

Stress tests:

- *Revealed preferences*: the Ideas audit already sorted riders by hand, and its words were "one-sentence Ideas" and "a few lines per item"; the riders it attached to this unit each say "one sentence" or "one clause" in their own text, and the two it found passed over say "one more sentence" and "say in `guides/`…". The Ideas' own words are what was used in practice.
- *Push to extreme* (for 7): a rider that says "one sentence" and turns out to need thirty lines. The admission test cannot see that. Change: the criterion written into the brief carries the cap itself ("if it needs more than about ten changed lines outside tests, leave it out and say so in the research doc"), so the loop, which can count, applies the number.
- *Boring alternative*: candidate 6. It is two lines, and it would have caught all five. It fails when an Idea says "rides with the next unit on X" about a real feature; the size words cost two more lines.

### Decision

```
┌─ DECISION: what "a few lines" means when step 8 attaches a rider ───────┐
│ 4 candidates survived step-3 pruning · scored on the step-4 axes        │
└──────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                      effort      risk     coverage      key downside
  ───  ────────────────────────────  ──────────  ───────  ────────────  ───────────────────────────────
   7 ★ words, structure and a cap    ◐ 7 lines   ● low    ● 3/3 hard    ◐ an unsized rider waits (mitig.)
   3   the Idea's words alone        ● 4 lines   ◐ med    ● 3/3 hard    ◐ a sentence that needs a test file
   4   structure alone               ● 4 lines   ◐ med    ● 3/3 hard    ○ a large one-file change passes
   6   the marker alone              ● 2 lines   ○ high   ● 3/3 hard    ○ a rider of any size joins

╭─ [7] words, structure and a cap   ★ recommended ─────────────────────────╮
│ effort    7 lines of skill text          risk   low                      │
│ coverage  3/3 hard · 4/4 soft                                            │
│ hypothesis  If chosen, each of the next three briefs whose paths an Idea │
│             says it rides with carries it as a criterion or names it on  │
│             its 8. line with the reason; counter-evidence = a rider      │
│             found passed over.                                           │
│ stress-tests applied                                                     │
│   · Revealed preferences → the audit sorted by the Ideas' own words     │
│   · Push to extreme → the cap goes in the criterion, for the loop       │
│   · Boring alternative → the marker alone admits a real feature         │
│ key downside  an Idea that rides but names no size is left (mitig.: the │
│               8. line names it, so it is seen each time)                 │
╰──────────────────────────────────────────────────────────────────────────╯

▶ recommend [7] words, structure and a cap · confidence 85%
```

**Path A.** A rider is an Idea whose own text (a) says it rides with, or waits for, a unit that touches a path the brief changes, (b) calls its change one sentence, clause, line, field or table row, or "a few lines", (c) names only paths inside the brief's `Paths:` (a review brief: the paths its criteria name), and (d) needs no owner call, host step or new file and is named by no open entry or watch. Its criterion in the brief carries the cap for the loop: more than about ten changed lines outside tests, and the loop leaves it out and says so. One that passes (a) and fails another test stays in Ideas and is named, with the test it failed, on the record's `8.` line.

See alternatives considered → Pruned candidates below.

**Pruned candidates and why.** `[1]`: not applicable from text. `[2]`: no diff exists yet; kept as the loop's cap. `[3]`: no bound on kind. `[4]`: no bound on size. `[5]`: length is not size. `[6]`: any size joins. `[8]`: a dispatch and a judgment. `[9]`: a loop and a merge entry per sentence. `[10]`: unbounded. Prior pruning grep: no matches found.

**Stress-test mitigations.** How to read: *Push to extreme* mitigation — moved the numeric cap from the cycle's admission test into the criterion the loop reads, after the move showed the cycle cannot count a diff that does not exist.

**Consequences.** Easier: a small Idea reaches the next unit on its file without anyone remembering it. Harder: an Idea must be worded with its size to ride.

**Revisit triggers.** A rider is found passed over although its Idea passed all four tests. Two riders in a month are left out by their loops for the ten-line cap. A unit is split or sent back in review because of a rider.

## Design choice 4: how tracked content is kept out of the paste (divergent design, review pass 3)

**Not built** (dispatch 3, the owner's answer to Q-380), like Design choice 2: the listing call went with the paste. What this section found still holds for whoever writes the entry by hand: the gate's refusal calls a tracked directory "untracked or ignored" when the merge replaces it with a file, which is why the one sentence says the paste moves nothing git tracks.

Review pass 2 had the listing call mark a tracked directory by inference (a real directory at an added path with a deleted path under it, from the call's third word). Pass 3 ran the case the inference misses: a tracked directory `t` whose only file is `t/a b`. The gate shows that deleted path as `?`, the path rule leaves it out of the third word, the call printed a plain `t`, the paste moved it, and `git status` showed a tracked deletion.

Prior pruning grep: no matches found for [ls-files, tracked director, move aside, held-] in `docs/decisions/*.md` "Pruned candidates" sections (one hit, decision log row 86, is about the release paste's checkout, not this choice).

### Candidates

1. Do nothing: list what the gate names, and let the paste move it.
2. The mark as pass 2 built it: inferred from the deleted paths the call is given.
3. As 2, with a rule in prose: when any deleted PATH was left out, or the deleted list cannot be passed whole, write no paste.
4. Ask the index inside the listing call: `git ls-files` for each line it would print, and mark a line the index tracks something at or under.
5. Ask the index in a second command the orchestrator runs over the call's output.
6. Mark every real directory at an added path, and never put a directory in the paste.
7. Have the paste ask git itself, on the host, before each move.
8. Change the gate's test so a tracked directory the merge replaces passes. (Ideal if scope were free.)
9. Have the paste refuse to move any directory.

Health check: 2, 3 and 6 infer from what the call can see without git; 4, 5 and 7 ask git, in three different places; 8 moves the fix to the cause; 1 and 9 are the naive ends. Covered.

### Constraints

- **T1 (hard, the brief's "moves nothing destructively", and step 9's own stop).** The paste is never handed tracked content, whatever name git can track. success: a bats case on a real repository whose tracked directory holds only a file named `a b`; after the paste, `git status --untracked-files=no` prints nothing.
- **T2 (hard, repo H2).** When the check cannot answer, the line does not reach the paste. success: a bats case with no repository, where the line is marked.
- **T3 (hard, the brief).** The skill's text alone: no change to the gate's scripts.
- **T4 (hard, design choice 2's P6, kept).** The host paste runs no git.
- **repo S4 (soft).** A mechanical step in a tested line, not a judgment in prose.
- **repo S3 (soft).** One source of truth: whether a path is tracked is asked of git, not inferred.
- **repo S2 (soft).** Few lines of skill text.
- **T5 (soft).** The entry can say of each line whose it is (the owner's to move, or waiting on the gate) without giving the owner a command to run.

### Match and prune

| # | T1 | T2 | T3 | T4 | S4 | S3 | S2 | T5 | Verdict |
|---|---|---|---|---|---|---|---|---|---|
| 1 | ⚠ | | | | | | | | pruned: T1 (pass 2's finding) |
| 2 | ⚠ | ✗ | ✓ | ✓ | ✓ | ✗ | ✓ | ~ | pruned: T1 (the case pass 3 ran) |
| 3 | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ~ | ✗ | survives: but with no paste the entry still lists the directory, and cannot say which kind it is |
| 4 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | survives |
| 5 | ✓ | ~ | ✓ | ✓ | ~ | ✓ | ~ | ✓ | survives: matching git's output back to the call's lines is a second step, by prefix, that can be skipped |
| 6 | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✗ | survives (weak): the owner's own folder at an added path is no longer moved |
| 7 | ✓ | ~ | ✓ | ⚠ | ✓ | ✓ | ✗ | ~ | pruned: T4 |
| 8 | ✓ | ✓ | ⚠ | | | | | | pruned: T3 (handed to the cycle: "For the dev cycle", Idea 1) |
| 9 | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✗ | pruned: the same effect as 6 by a line in the paste, which would need its break sweep again |

### Tradeoff matrix

| Approach | Effort | Risk | Coverage | Key downside |
|---|---|---|---|---|
| 4 ask the index in the call | one changed clause in the call; its bats case moves to a real repository | low to medium | 4/4 hard, 4/4 soft | The call is no longer free of git: a git that cannot answer marks every line, and the brief is left out until someone reads its error |
| 3 no paste when a deleted name was left out | one sentence | low | 4/4 hard, 1/4 soft | The owner is left to tell a tracked directory from their own |
| 5 a second command | two sentences and one command line | medium | 4/4 hard (T2 by prose), 2/4 soft | Matching output to lines is a judgment |
| 6 never move a directory | one clause in the call | low | 4/4 hard, 2/4 soft | Does less for the owner's own folder, and still cannot say which kind a directory is |

Falsifiable hypotheses:

- 4: If chosen, no paste filed under this rule leaves a tracked change in the checkout; counter-evidence would be an iteration stopped for "has a tracked change" after an owner ran the paste, or a brief left out of an entry for a line git does not track.
- 3: the same first half; counter-evidence would also be an owner asking which of the listed things is theirs.
- 5: the same; counter-evidence would be an entry whose files include a line `git ls-files` prints something under.
- 6: the same; counter-evidence would be an owner's folder left in the way after the paste, twice.

Stress tests:

- *Boring alternative* (3): one sentence and no code. It closes the hole and tells the owner less: with no paste the entry still lists `t`, and an owner who moves it by hand makes the tracked change the rule exists to prevent.
- *Failure-driven* (4; planted git state, the subject of the override log's row of 2026-11-10 on the release paste): `git ls-files` starts a planted fsmonitor, and a planted pager on a terminal (pass 3's submitted-claims check ran both). Change to 4: the call's query is `git --no-pager -c core.fsmonitor=false ls-files`, and its bats case plants both and asserts neither ran. A session that plants them is a hostile one, which constraint S1 puts out of scope, and the gate's own `land()` already runs `git status` in the same checkout, so the query adds no reach; the two flags cost nothing.
- *Push to extreme* (4): a merge with 2,000 added paths, each in the way, is 2,000 git processes of a few milliseconds each. Only a line that exists is asked about, and the call runs only after a refusal. No change.
- *Invert the thesis* (2 kept the call free of git, and its test free of a repository): nothing of that survives a name outside the path rule, which the gate hides as `?` and no inference from the gate's lines can see.

### Decision

```
┌─ DECISION: how tracked content is kept out of the paste ────────────────┐
│ 4 candidates survived step-3 pruning · scored on the step-4 axes        │
└──────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                        effort        risk     coverage      key downside
  ───  ──────────────────────────────  ────────────  ───────  ────────────  ───────────────────────────────
   4 ★ ask the index in the call       ◐ call+case   ◐ l-m    ● 4/4 hard    ◐ git in the call (mitig.)
   3   no paste on a left-out name     ● 1 sentence  ● low    ● 4/4 hard    ○ owner must tell whose it is
   5   a second command                ◐ 2 sent.     ◐ med    ● 4/4 hard    ◐ matching is a judgment
   6   never move a directory          ● 1 clause    ● low    ● 4/4 hard    ○ owner's folder left in place

╭─ [4] ask the index in the call   ★ recommended ──────────────────────────╮
│ effort    one clause of the call; its case on a real repo   risk  l-m   │
│ coverage  4/4 hard · 4/4 soft                                            │
│ hypothesis  If chosen, no paste filed under this rule leaves a tracked   │
│             change; counter-evidence = a stop for "has a tracked         │
│             change" after an owner ran the paste, or a brief left out    │
│             for a line git does not track.                               │
│ stress-tests applied                                                     │
│   · Boring alternative → no paste still lists the directory             │
│   · Failure-driven → --no-pager and core.fsmonitor=false, both tested   │
│   · Push to extreme → one git per existing line, after a refusal only   │
│   · Invert the thesis → inference cannot see a name shown as "?"        │
│ key downside  the call is no longer free of git (mitig.: a query that   │
│               fails marks its line, so it fails closed)                  │
╰──────────────────────────────────────────────────────────────────────────╯

▶ recommend [4] ask the index in the call · confidence 80% · runner-up [3], axis = the entry can say whose each line is vs no git in the call
```

**Path A.** The listing call asks the index about each line it would print (`git --no-pager -c core.fsmonitor=false ls-files -- "./LINE"`), prints the line plain when git answers with nothing, and marks it ` (tracked)` when git prints anything or fails. Why: it is the only surviving option that meets every soft constraint, and the repo's stated preference on the axis of disagreement is S3's one source of truth (tracked is what the index says) with S4's mechanical step in a tested line.

See alternatives considered → Pruned candidates below.

**Pruned candidates and why.** `[1]`: the paste moves tracked content. `[2]`: misses a tracked directory whose deleted names are outside the path rule. `[3]`: closes the hole, but the entry cannot say whose a listed directory is. `[5]`: a second step whose matching is a judgment. `[6]`: leaves the owner's own folder in place and still cannot say whose it is. `[7]`: git on the host. `[8]`: the gate's scripts. `[9]`: as 6, in the paste. Prior pruning grep: no matches found.

**Stress-test mitigations.** How to read: *Failure-driven* mitigation — added `--no-pager -c core.fsmonitor=false` to the query and a planted fsmonitor and pager to its bats case, after the move showed a plain `ls-files` starts both.

**Consequences.** Easier: every line in the paste is one the index tracks nothing under, so a mixed directory (tracked files and the owner's own) and a tracked file missing from the working tree are covered too. Harder: the call's test needs a repository; a brief with a marked line is left out of the entry whole, so its other files wait with it.

**Revisit triggers.** An iteration stops for "has a tracked change" after an owner ran the paste. A brief is left out of an entry for a line `git ls-files` prints nothing under. The gate's test is changed (Idea 1): the query and the mark then go.

## Other choices (fewer than three viable options)

- **Item 1, one entry or one per brief.** One entry, slug `main-checkout-files`, rewritten each iteration from that iteration's refusals: the global rule collects terminal entries into one paste, and `image-lag` and `migrate-ID` are found the same way. The alternative (one per brief) would file two entries for two briefs stopped by one folder.
- **Item 1, where the paste's variable text goes.** The main checkout's path and the date are arguments too, so both fixed words are written as they stand and the test can run the literal line. The alternative (substituting them into the body, as the release paste does with A and M) puts a path into shell text.
- **Item 2, what the line is built from.** Only the gate's `rubric` lines and `path` lines, in plain words; the loop's marker and research doc are named as the loop's own report and never as the record. The alternative (reading the loop's report for who reviewed) would be a judgment about text the loop wrote (H4).
- **Item 2, the line's label.** `**How it was reviewed:**`, the same in a merge entry and under a `merged` line, so one grep finds both.
- **Item 3, where the asks go in the release entry.** Directly above the paste, under `**Also at this release:**`, the paste unchanged and last (the first design put them below it; the pre-mortem's third story moved them): its shape is pinned by a 100-line test after three failures (FP-179), and Q-167's own note (append `| tee`) is an ask the owner can follow by hand, which the watch's line can say.
- **Item 3, what the close does with an unanswered ask.** It stays in its watch for the next release entry, and the record and final message name it; the brief forbids a new entry, and the closed entry takes two lines only.
- **Rider, the portable list.** `xargs -r` in front of the d6 line, reading a file of names, with no restatement of the d6 path (S3). `xargs` exits 123 when the command exits 1 to 254 (GNU xargs 4.9.0 here; its manual says 1 to 125), and 124 when it exits 255, so the sentence says to read 123 as the check's own non-zero exit.
- **Item 1, a tracked directory the merge replaces with a file** (review pass 2; pass 3 found the mark incomplete and Design choice 4 replaced how it is made). The listing call marks it `(tracked)` and the skill keeps it out of the paste. The alternative (list it as the gate names it) has the owner move tracked content aside, which leaves a tracked change and stops the next iteration.
- **Item 4, where a rider left out is recorded** (review pass 2). Inside the record's `8.` line, in its `briefs:` text, which is free. The alternative (a fixed ending on that line) adds a field the record template does not show, and the template is fingerprinted.
- **Where the plan lives.** In this doc (the section below), as the last loops did; no separate plan or checkpoint file, since implementation follows in the same session.

## Plan

Approach: tests first (one behaviour case for the paste, one pin case for the new lines), then the skill text in one commit per item group, each edit outside the three fingerprinted regions, then the brief's Status line in the final change.

Steps:

1. `test:` add two cases to `test/scripts/build-loop-orchestrator.bats`: (a) the paste, extracted from the skill, run under `sh`, `bash` and `zsh`; (b) pins for each new sentence, by section. Both fail before step 2. (~110 lines)
2. `feat:` step 7: the `**How it was reviewed:**` line in the merge entry and under a `merged` line (item 2); the `main-checkout-files` entry and its paste (item 1). (~30 lines)
3. `feat:` step 0.1: the list of what waits for a release, read when the entry is written and before it is closed (item 3). (~12 lines)
4. `feat:` step 8: riders (item 4). (~9 lines)
5. `feat:` the three one-sentence riders: step 6 (stage a moved brief again), the Rules (a list through `xargs`), the Wait paragraph (a fallback wakeup). (~8 lines)
6. Run the pinned suites, `scripts/hermeticity-lint --root .`, `scripts/confine-tests.sh --probe`, `scripts/health-check.sh` (output to a file).
7. pr-prep step 0 (failure-pattern advisory) and the review-fix loop; then set the brief's `Status:` to done and write the marker.

Implementation order: `1 → [2, 3, 4, 5] → 6 → 7`.

Size estimate (before implementation): the skill grows by about 55 lines (1154 to about 1210; it is one file of prose that already exceeds the 500-line guideline and is not split by this unit: every step refers to the others by number). The test file grows by about 110 lines.

Estimated context cost: Research ~120k, Implementation ~40k, Review ~40k.
Actual context cost (post-implementation): see "What was built" below.

Test specification (no `docs/working/test-strategy-…` file exists; the gaps are listed here by hand, since the change is prose plus one shell line):

| Test case | Expected behavior | Level | Diagnostic expectation |
|---|---|---|---|
| G1 the paste moves what is there | each named file, a nested one and a dangling link included, ends under `.worktrees/held-STAMP/` at its relative path with its bytes; one `moved` line each | integration | the paste's output and a listing of both trees |
| G2 the paste overwrites and deletes nothing | a second run prints `left, already held` and changes no byte; an absent path prints `not there` | integration | a checksum list before and after |
| G3 the paths are data | a list holding `$(touch X)`, a backtick form, `;touch X` and a quote creates no X | integration | which marker file exists |
| G4 a broken copy fails closed | with a newline in place of each blank in turn, typed and piped, no file moves but a named one, no named file is run, and no file is lost | integration | the break position and the shell |
| G5 the wrong number of arguments moves nothing | two or four arguments: one `nothing moved` line | integration | the output |
| G6 the paste is alone on its line and the release paste is still the only line of its shape | one match each | unit | the matching lines |
| G7 each new sentence is in its section | the phrases of items 1 to 4 and the three riders | unit | the missing phrase |
| G8 no fingerprint moved | `convention-migrations.bats` passes unchanged | characterization | the fingerprint line it prints |

Failure modes considered:

| Failure mode | Guard |
|---|---|
| A broken copy of the paste runs the owner's untracked script, or moves a file the entry did not name | G4; one `:`-joined argument with a leading `:`; exactly three arguments |
| The paste loses a file (overwrites a held copy, or moves onto an existing path) | G1, G2; it tests the destination before `mv` and never passes `-f` |
| A new sentence lands inside a fingerprinted region and forces a migration | G8; each edit's place is named in the steps above |
| A new line breaks a pinned phrase or adds a third `--force` or a second line shaped like the release paste | G6; the whole orchestrator suite |
| The release entry's close loses an ask because the closed entry cannot carry it | Structural: the ask lives in its watch, which stays open until its own criterion is met |

`/pre-mortem`: not triggered (no enforcement file by `hooks/live-verify-gate.sh`'s patterns, under 500 lines, no irreversible step). `/architecture-review`: not triggered (one module, `skills/dev-cycle/`, and its test file).

Risks: the skill is prose an agent follows, so a sentence can be right and still be misapplied; the pins hold the words, not the behaviour, except for the paste. The `Also at this release` asks are written by the cycle from watch text: an ask that is itself a command is a second thing for the owner to run after the install, which the global rule on one paste per terminal entry tolerates only because the ask is a different task (a check after the install, not part of it).

## What was built, and where it left the plan

- Steps 2 to 5 landed as one commit (cb13bf67), not four: the edits were written together. Step 1's tests are their own commit (984a9830) and fail against the skill before it.
- **Size (S2), before review** (after it: see "Review pass 1"). The skill grew by 85 lines, 1154 to 1239 (89.8 to 97.8 KB, 9%), against the 55 estimated; the paste alone is one 757-character line. By hunk (`git diff -U0 4e006c48 -- skills/dev-cycle/SKILL.md`): net lines added, step 7's two new paragraphs 43, the release list 17, riders 14, the Rules' list sentence 6, the wakeup 3, step 6's sentence 2. The skill is read once per iteration, not on every session (it is not always-loaded context), so the cost is about 2,000 tokens per iteration. Why it pays: each item replaces something the owner learned days late, and the two longest (the entry and its paste) replace a hand-written entry (Q-368) that took an iteration's judgment to produce.
- **pr-prep's step 1a count**: 254 changed lines outside `docs/` against 4e006c48 at 996c2e93 (the cap is about 400).
- **pr-prep's step 1c fallback fired** on the total line count (781 at the time, 536 of them this doc), so a pre-mortem ran on the diff: `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`. Six of its seven stories changed the skill before review (commit 996c2e93): the paste says so when it cannot enter the checkout; a rider its loop left out returns to Ideas when the brief closes; the release entry's asks sit directly above the paste, not below; an open `main-checkout-files` entry is rewritten only when its briefs or files differ; MAIN_WT in that paragraph stands for whichever worktree has the default branch checked out; and `xargs`' exit 123 does not hide a d6 refusal.
- **Test G4 changed its claim.** A break inside the guard word can leave a valid guard, which then does what the whole line does. So the invariant tested is: a broken copy does exactly the whole line's move or nothing, and never runs a named file; and a break anywhere after the guard word moves nothing.
- **Mutation checks** (run outside the suite, in a throwaway tree holding the test case and a changed copy of the skill): a guard that never matches (a break before a path word of the program ran the named script; the word's number depends on the draft, and commit 984a9830's "67th word" was a draft's); no argument count (a word short moved files); the list passed through `eval` (shell text in it ran); the destination test removed. Each failed the paste case.
- **Context cost (actual)**: Research ~150k, Implementation ~90k (the paste took three shapes), Review: see Review.

## Review pass 1 (2026-11-25): what changed

The pass ran the code-review skill as a loop pass at b240972f: one fact-check agent (33 claims: 26 verified, 6 mostly accurate, 1 incorrect), then the security, performance and API-consistency critics and the tech-debt triage, in parallel, and a self-eval of the skill. No red. Rubric: `docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md`. What the fix commit changed, by finding:

- **The listing step was `ls -d`; it is now one tested read-only call** (fact-check claim 19, performance 3, tech-debt 1, security 1). `ls -d` over the added paths missed a second file sitting where the merge adds a directory, and followed a link in a parent directory, so the paste could be handed a file that lies outside the checkout. The call mirrors the gate's own loop (`scripts/build-loop.sh:1836-1846`): for each added path, the highest directory above it that is a link or a non-directory (unless the merge deletes it), else the path itself when it is there. A new bats case held it to the gate's two tests by their text (since review pass 2 it holds the gate's whole loop over the added paths, so a change to any line of that loop fails the case).
- **The paste moves nothing behind a link** (security 1, Medium). The gate's test (`-e`) follows a linked parent directory, so its refusal can name `data/README` where `data` is a link to a folder outside the checkout; the first paste would then have moved the outside folder's file. The program now names the link and leaves the file; the link itself, when the listing names it, is moved as a link.
- **MAIN_WT keeps one meaning; the refusal's worktree is DEF_WT** (API-consistency 1, self-eval 4), and the entry must say that on the host the paste's third quoted word becomes the checkout's path there (API-consistency 2). A DEF_WT outside the path characters means no call and no paste (security 5).
- **The entry's contents are listed in order**, with its question, its `**If you say no:**` line and the interim (API-consistency 8), and a clause says why it stays its own terminal entry (API-consistency 11).
- **"How it was reviewed" has a wording for every kind of line the gate prints** (API-consistency 4, tech-debt 2, self-eval 8): `unread` beside a read rubric, `superseded`, and the no-path `none`. The bats case counts the kinds of line `scripts/lib/rubric-check.sh` prints (six), so a seventh fails it.
- **The release list**: an item opens `- Ask: `, so copied text can never open with an ID or an answer label (security 2, API-consistency 5); the block says the asks are the watches' own, not checked as the paste is, and a command sits in a code span (security 3); the asks are found with one `grep` naming three patterns instead of a read of the whole file (performance 2); the order list of the release entry names the block, and "Exit 0" starts its own sentence with the read before the close (API-consistency 9); an open `image-off-main` entry carries the block too (API-consistency 10); a watch from before the rule gets its line when step 3 next reads it (self-eval 1, tech-debt 3); the reply written back into a watch has a fixed shape that opens with the date (API-consistency 5, self-eval 3).
- **Riders**: a dropped brief's riders go back to Ideas as their own lines, said in step 6 as well as step 8 (fact-check claim 27, API-consistency 7, self-eval 6); the `8.` line's addition has a fixed form, `; riders left: IDEA (the test it failed)`; the paragraph says the hold rule covers Now and Next items (API-consistency 6).
- **The xargs sentence** is limited to `dev-cycle.sh` check modes, since xargs would hide the exit 2 a `build-loop.sh` answer rests on (self-eval 7), and its `grep` no longer keeps an empty line.
- **The paste test** breaks the line before every word of the guard, before each of the four words after it, and inside the program before every fifth word and every path word, with fold widths in steps of 16 (performance 1): about 5 s instead of 9 on a quiet machine (5.6 s in pass 2's run; 8.7 to 26 s in pass 3's runs, with other loops' suites loading it).
- **This doc and the pre-mortem**: "Five" is "Six"; two citations corrected; the "67th word" dropped.

Declined, each with a row in `docs/reviews/override-log.md`: the gate printing every blocking path itself, and rendering the paste (tech-debt 1 and 4: the gate's scripts, out of this brief's scope; see "For the dev cycle"); the wording pins and the skill's size (tech-debt 5 and 6: carried); a paste line too long for a terminal without a line editor (performance 4).

Size after the fixes: the skill is 1264 lines and 100.5 KB (1154 lines and 89.8 KB at 4e006c48: 110 lines, 10.7 KB, about 2,700 tokens per iteration, of which the two shell lines are 1.5 KB); pr-prep's step 1a count is 379 changed lines outside `docs/` (the limit for a unit under review is about 800).

## Review pass 2 (2026-11-25): what changed

Iteration 2 of 3, a loop pass over pass 1's fix commits (`b240972f..5ff17c20`), run by the second dispatch of this brief. One fact-check agent (37 claims: 28 verified, 6 mostly accurate, 1 incorrect, 2 unverifiable), then the security, performance and API-consistency critics and the tech-debt triage in parallel. No red. Eight ambers (rubric rows A11 to A18) and 23 advisory rows (C21 to C43), in the same rubric file. Before the pass, the fix-drift check (`scripts/lite-review.py --range b240972f..HEAD --mode fix-drift`) returned one Low "unverified claim" (the listing case greps `scripts/build-loop.sh` for text the diff does not show); the suite runs that grep and passes, so no edit followed.

What the pass-2 fix commit changed, by finding:

- **The owner's reply, copied into a watch, is held to the rule for subjects** (security 1, Medium at low confidence; A11). Step 0.1 guarded an ask copied from a watch into the release entry (`(withheld: …)` for text holding the four characters that open an HTML comment, a control character or bytes that are not UTF-8) but not the reply copied back into `docs/working/watching.md`. The critic ran it: a reply line holding `<!-- index:start -->` made `scripts/questions.sh index` drop every line after it (36 lines to 33). The reply now gets the same rule, and its line is bolded like the watches' other dated notes (API-consistency 6).
- **A tracked directory the merge replaces with a file is marked, not listed** (fact-check claim 2, security 2, API-consistency 8, tech-debt 3; A15). The gate's own test (`scripts/build-loop.sh:1838`) refuses such a merge with "holds an untracked or ignored d", the listing call printed `d`, and the paste would have moved tracked content aside, turning a retried refusal into a tracked change, which stops the iteration. The call now prints `d (tracked)` when a deleted path lies under a real directory at an added path (pass 3 replaced this inference with a question to the index: Design choice 4); the skill keeps such a line out of the files and the paste and says the brief waits on the gate's test. The prose also says "a file, link or directory at an added path" (an untracked directory there was always listed).
- **Step 6 carries the rule step 8 said it had** (fact-check claim 16, API-consistency 1; A12): a rider its loop left out goes back to Ideas when the brief closes done, said in step 6's own `done` arm; step 8 keeps one pointing sentence.
- **"How it was reviewed" words an `unread` line by the gate's own reason** (fact-check claim 11, API-consistency 2; A13): most `unread` lines are a rubric the gate read and could not use (no table, a malformed row), not a failed read, and only a `clean` line carries counts.
- **The record's `8.` line gains no field** (API-consistency 3; A14): pass 1's fixed ending `; riders left: …` was not in the record template, which is fingerprinted. A rider left is now named inside the line's existing `briefs:` text, and the paragraph says this naming is not the hold rule's. A pin holds the template's line as it was.
- **Citations and test text** (fact-check claims 27, 18, 19; A16 to A18): the `Asked:` check is at `scripts/build-loop.sh:2655` (pass 1's correction to `:2653` was itself two lines off); the paste case's comment names the sweep it rests on (every one of the 1,115 character positions of the line at 5ff17c20 as written out for a fixture, piped and typed); the listing case's title says "a real directory above an added path".
- **Smaller wording** (advisory): DEF_WT must start with `/` (security 3); a command in an ask that holds a backtick gets a double-backtick span (security 4); a listing call that fails is never read as "nothing in the way", and `Argument list too long` (measured by the performance critic at about 2,000 added paths of 60 bytes, the 128 KiB limit on one argument) means running it in parts (performance 1); "run that grep again" before a close, not a second read of the file (performance 4); the entry names the quoted word that holds DEF_WT, not its position, carries a send-back line, and a leftover open entry is named in the record too (API-consistency 4, 5); the held folder is "under WTB" (API-consistency 7); the list file is named by its full path, and xargs' 124 and 125 are named beside 123 (API-consistency 9).
- **Tests**: the listing case holds the gate's whole loop over the added paths (11 lines), not two of its lines, and prints a diff when it differs (tech-debt 1); each banned word in the two shell lines is named when it trips (tech-debt 4); the typed runs set `HISTFILE=/dev/null` (security 5: with `HISTFILE` only unset, an interactive bash writes `$HOME/.bash_history`, which the critic ran; the suite's own `HOME` was what kept it hermetic).
- **Docs**: the pre-mortem says which of its quoted mitigations later passes reworded (tech-debt 5); the self-eval's commit count names a command that reproduces it to within seven.

Mutation checks of the new assertions, in a throwaway copy of the tree: the listing call without its tracked branch, the tracked test without its `/` (so `wasnt/x.md` marks `was`), the gate's loop with its filter changed to take `T` paths too, and the reply's withheld clause removed. Each failed its case.

Declined, each with a row in `docs/reviews/override-log.md`: a test in the paste that DEF_WT is a checkout (security 3's second half: the likely slip is another checkout, which passes any such test, and nothing is lost); moving the rare-path paragraphs to a sibling file (performance 3: deferred to the trigger pass 1 set, the skill passing 110 KB); a per-case timeout on the paste case (performance 5); an exception clause in the global instructions for this entry's separate paste (API-consistency 5: that file is outside this brief's paths); the placeholder words' convention (API-consistency 11: the critic asks for nothing); the pass-1 tallies, which rest on reports that were not committed (fact-check claim 28). One finding matched a settled row and was not triaged again: the paste's length against a terminal's line limit (performance 2; pass 1's C6).

Out of scope under constraint S1 of `docs/constraints.md` (gates defend against honest slips, not a hostile session), reproduced by the fact-check and the security critic and not rated: a link planted inside `.worktrees/held-…/`, a list item `../x`, and a list naming a child before its parent. The listing call cannot produce the last two: its paths come from the gate's `path` lines.

Size after pass 2's fixes: the skill is 1283 lines and 102.1 KB (129 lines and 12.3 KB over 4e006c48, about 3,100 tokens per iteration at four bytes a token); the listing call and the paste are 673 and 950 bytes; pr-prep's step 1a count is 431 changed lines outside `docs/` (the limit for a unit under review is about 800). Review cost for pass 2: about 720k tokens over five agent runs (fact-check 230k, security 132k, performance 108k, API-consistency 141k, tech-debt 112k).

The Ideas this pass leaves for the roadmap are under "For the dev cycle".

## Review pass 3 (2026-11-25): the final confirming pass, and how the loop ended

Iteration 3 of 3: the whole branch at 4b125397, run as the code-review skill's final pass. Three fact-check replicates on one brief (36, 40 and 44 claims; merged by the most severe verdict: no Incorrect, seven Mostly accurate clusters, six Stale, two Unverifiable; about 40 clusters, three with differing verdicts), then the security, performance and API-consistency critics and the tech-debt triage in parallel, then one fact-check of the nine claims the critics submitted (seven Verified, two Mostly accurate, and two parts Incorrect: a proposed `git ls-files` check starts a planted fsmonitor and pager, and a premise that only step 6 reads a loop's research doc). No red. Fourteen ambers (rubric rows A19 to A32) and twenty advisory rows (C44 to C63).

**The pass was not clean, and the loop is at its cap.** `workflows/review-fix-loop.md` bounds the loop at three iterations and lets it exit when no red remains and every amber is resolved. Each amber below is fixed in the commit that records this pass (one is in history and cannot be edited; one stands with a revisit trigger). That commit was checked by the suite, by mutation checks of its new assertions and by the fix-drift check. No review pass has read it: a fourth pass needs the owner's word. The rubric therefore carries no "Loop closed" line.

What the pass-3 fix commit changed, by finding:

- **The listing call asks the index what is tracked** (security 2, Medium, run on a fixture; fact-check replicates 1 and 2; tech-debt 1; A20). Pass 2's mark missed a tracked directory whose deleted names are outside the path rule, and the paste then moved tracked content. Design choice 4 above has the options. The call's case now runs on a real repository with that directory, a directory holding tracked files and the owner's own, a planted fsmonitor and pager, and a file named `-n` (which dash's `echo` printed as nothing: the call uses `printf`), and asserts that the checkout has no tracked change after the paste.
- **The "How it was reviewed" line is held to the rule for subjects** (security 1, Medium, run on a fixture; A19). An `open` rubric line carries the rubric's Status cell, and the new line put it into the questions file in plain words: a cell quoting `<!-- index:start -->` made `scripts/questions.sh index` drop the entries after it. A clause holding such text is now written `(withheld: see PATH)`.
- **A listing call that fails says so by its exit status** (all three replicates, API-consistency 6, performance 2, tech-debt 2; A21). The call exited 0 when it could not enter the checkout. It now exits 1; the sentence names 128 KiB as the limit on one word (two replicates measured it: a word of 131,071 bytes runs, one of 131,072 fails), does not quote the shell's message (zsh words it in lower case), has joined runs print each line once, and leaves a brief out when its call still fails.
- **An `unread` rubric line, again** (all three replicates, API-consistency 1; A22). This is the same sentence pass 2 reworded (A13), flagged a second time, which `workflows/review-fix-loop.md` calls a re-fire: the first fix changed the paraphrase, and any paraphrase misstates some form of the line. The deeper fix quotes the line's own words after its PATH ("the gate could not check PATH: REASON"), and the sentence that reads `unread` lines alone as "no review record" now leaves out the two forms where the gate did read the rubric (a malformed row; commits that could not be listed), which the submitted-claims check ran.
- **One rule for a brief with a tracked line** (API-consistency 2; A23): it is left out of the entry whole, named in the record and the final message as waiting on the gate's own test, with one agent work item in the Rules' words; with no brief left there is no entry, and the two cross-references say "when it files one". A DEF_WT that fails the path rule now files no entry (a terminal entry without a paste is outside the global grammar: API-consistency 5).
- **Records** (A24 to A28): the rubric's A3, A7 and C10 cells and the override log's C15 row said what pass 2 later replaced (the log is append-only, so a new row corrects it); this doc's "Below the paste", "two bats cases", "unset `HISTFILE`" and "exits 1 to 125" are corrected; FP-195 (FP-194 until dispatch 3's merge of main renumbered this branch's entries; see "Dispatch 3") is reworded for what was fixed (the skill's listing, not the gate); commit c4a6e020's note "cannot land through the gate at all" holds only while a worktree has the default branch checked out, and is in history.
- **Smaller wording** (advisory): the Rules' filter is `command grep` (in the orchestrator's shell `grep` is a function that runs another grep, which let a name ending in a carriage return through: security 3); a reply is one line (security 5); a loop says a rider was left out on a line starting `Rider left out:`, so step 6 searches for it instead of reading a research doc that can be 77 KB (performance 1); the entry's send-back and interim lines are named by their labels (API-consistency 4); the In flight line names riders as `riders: IDEA; IDEA` (API-consistency 11); a reply told in session that cannot be written leaves its ask unanswered (API-consistency 10); an older watch gets its release line from whichever step next edits it, since step 3's own text carries no such duty (API-consistency 9).
- **Tests**: the Rules' expression is read from the skill's own line, not typed again; the pin on the gate's two refusal strings went (the listing case holds the loop that prints them); the listing case's failure message says what goes when the gate's test is fixed (tech-debt 5, 6).

Mutation checks of the new assertions, in a throwaway copy of the tree: the index never asked; a failed query read as untracked; a plain `ls-files` (the planted fsmonitor then runs); no `exit 1` on a failed `cd`; `echo` for a plain line; the review line's withheld clause removed; the Rules' filter without `command`. Each failed its case. Three of them fail first on a check of the call's text, so that check was switched off in the copy and they were run again: each then failed on behaviour.

Declined or deferred, each with a row in `docs/reviews/override-log.md`: a step that collects a merged unit's follow-ups (tech-debt 7: Idea 6 under "For the dev cycle"). Stood, with a revisit trigger in the rubric: the rider screen's fourth test needs each candidate Idea checked against open entries and watches (the submitted-claims check on performance's endorsement; A30). Matched a settled row and not triaged again: the counts that rest on earlier passes' uncommitted reports (pass 2's C42).

Not covered by any pass (stated so the absence is visible): a checkout on a filesystem that folds case, where a tracked `README.md` would answer the existence test for an added `Readme.md` (the index query is case-sensitive, so the paste could be handed the tracked file; this sandbox has no such filesystem to test on); an interactive zsh as the host shell that reads a typed copy of the paste (the cases run `zsh -c`).

Size after pass 3's fixes: the skill is 1296 lines and 103.3 KB (142 lines and 13.5 KB over 4e006c48, about 3,400 tokens per iteration at four bytes a token); the listing call and the paste are 746 and 950 bytes; pr-prep's step 1a count is 460 changed lines outside `docs/` (limit about 800). Why the growth pays is argued under "What was built" at 85 lines; at 142 the argument is the same and its cost is two thirds larger. Beyond the text, the change adds per event: one grep of the watches file when a release paste is written (867 bytes of output today), one search of a loop's research doc when a brief with riders closes done, and, on a refusal for files in the main checkout only, the listing call with one index query per line it prints. No new agent dispatch (checked by the submitted-claims fact-check).

Review cost for pass 3: about 1.42 million tokens over eight agent runs (three fact-check replicates at 239k each, security 140k, performance 133k, API-consistency 172k, tech-debt 120k, submitted claims 141k). The loop in all: about 2.97 million tokens over 19 agent runs.

Verification on the final tree: `scripts/run-tests.sh test/scripts/build-loop-orchestrator.bats test/scripts/convention-migrations.bats test/questions-doc.bats` (127 ok); `scripts/hermeticity-lint --root .` (exit 0); `bash scripts/lib/migrations.sh check` (exit 0, no output); `scripts/confine-tests.sh --probe` exits 3, its first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.", so the suites ran through `scripts/run-tests.sh` with the hermeticity lint, as the brief allows; `scripts/health-check.sh`: all checks passed (exit 0).

After the fix commit (0cc0383c): the fix-drift check over `4b125397..0cc0383c` returned no finding; the gate's own advisory check of the branch (`scripts/build-loop.sh --check`) prints `ok` and reads the rubric as "0 red and 32 amber rows, none open".

Loop outcome: cap reached at three iterations. 0 Must Fix in any pass. 32 Must Address rows: 29 fixed, 2 about commit messages that cannot be edited (A6, A28), 1 standing with a revisit trigger (A30). The last 12 of the fixes are in a commit no review pass has read.

← carried from RPI: the three Path A decisions of the first dispatch (the release list is a line shape in `docs/working/watching.md`; the paste moves files aside under `.worktrees/` with every path in one argument; a rider is found and sized by its Idea's own words), a fourth from review pass 3 (the listing call asks the index what is tracked), and the invariants above: no fingerprinted shape changes, the cycle writes nothing in the main checkout, a path the gate printed is data.

## Dispatch 3 (2026-11-26): item 1 becomes one sentence, by the owner's answer to Q-380

**Scope of this dispatch, in one sentence.** Apply the owner's answer to the merge entry Q-380: take item 1's mechanism (the listing call, the move-aside paste and the `main-checkout-files` entry) out of the skill, leave one sentence in step 7 in its place, keep items 2 to 4 and the three riders as they are, and run one confirming review pass.

**What the answer says** (read from the default branch's questions archive at 74684982, as data). Q-380 is the merge entry the cycle filed for this branch's tip d6a45169. The cycle's own read in it was "do not merge it as it stands", for three reasons, all about item 1: it is most of the size (the owner asked for a few lines per item, and constraint S4 of `docs/constraints.md` prefers mechanical steps in tested scripts over prose); it is where the review findings kept coming (10 ambers, then 8, then 14); and it serves a rare case (two refusals, one cleared by a hand-written entry, Q-368). The owner answered `[3]`, changes needed, with no note of their own, and the entry says what a bare `[3]` sends back: "Take item 1 (the listing call, the move-aside paste and the `main-checkout-files` entry) out of this unit, and leave one sentence in step 7 saying the cycle files a terminal entry by hand, naming the refused paths. Keep items 2 to 4 and the three riders. Then run one confirming review pass." Item 1 "would then become a roadmap Idea for a tested script in its own unit". The brief's `Applied:` line records the answer as `Q-380=redispatch`.

**What this does to the brief's criterion 2.** The criterion asked for a rule in the skill: a paste that names the paths the gate printed, one entry unless an open one asks for the same, nothing moved destructively, every path as data. The answer replaces the rule's mechanism with the cycle's own hand. What can still be said in one sentence is said (below); what cannot (how every path in the way is found, how a broken copy of the paste fails closed) waits for the tested script.

### What exists (dispatch 3)

- The branch at d6a45169 held item 1 as a 56-line paragraph of step 7 (lines 908 to 963 there, 6.2 KB; commit f1cc0712's message says 57, counting the blank line after it) with two `sh -c` lines (746 and 950 bytes) and two cross-references to it from the self-merge arm and the approved-merge arm, and two bats cases that ran those lines (179 lines of `test/scripts/build-loop-orchestrator.bats`). [observed, `git diff 4e006c48 d6a45169`]
- The gate's two refusal lines for a file in the way are unchanged on main (`scripts/build-loop.sh:1838` and `:1844`) and are tested by `test/scripts/build-loop-merge.bats:135-136` and `:169-170`. Each prints its path through `showpath` (`scripts/build-loop.sh:1408`), which prints a path only when every character is a letter, a digit or one of `. _ / -` (`NAMECHARS`, `scripts/lib/dev-cycle-read.sh:208`), and a lone `?` otherwise. So a path quoted from a refusal line is either made of those characters, which a shell expands nothing in, or the one character `?`, which names no file and which a shell would expand: it must never go into a paste. [observed; the first version of this line left the `?` out, which the confirming pass's fact-check found]
- Q-368 (`docs/working/questions-archive.md`, slug `move-untracked-fact-check-output`) is the one entry of this kind written by hand so far: a question, an `**If you say no:**` line, why it is the owner's, what the paste does and where the files go, one `mv` in a fenced block, a send-back line and an interim. The owner answered it `done`. [observed]
- The skill's Rules already hold every entry to the global grammar (a `you: terminal` entry carries one copy-pasteable block and an interim; "So an owner can read an entry cold, each one opens, right after its one-line question, with a line `**If you say no:** WHAT`"). A hand-written entry needs no new rule for its shape. [observed, `skills/dev-cycle/SKILL.md`, "Attention is the budget"]
- `skills/dev-cycle/SKILL.md` is unchanged on main since this branch's base (`git diff 4e006c48 39266066 -- skills/` is empty), so the merge of main brought no change to it. [observed]
- Main gained its own FP-191 in `docs/failure-patterns.md` after this branch took FP-191 to FP-194. The merge of main at 39266066 (commit e6cff0e5) kept both sides and renumbered this branch's four entries FP-192 to FP-195, in the same order. Three commit messages and one rubric row name entries by their old numbers: a61dc49c (FP-191 and FP-192, now FP-192 and FP-193), c4a6e020 (FP-193 and FP-194, now FP-194 and FP-195), 0cc0383c and the rubric's row A25 (FP-194, now FP-195). The rubric carries a note beside A25; the messages cannot be edited. [observed]

### Design choice 5: what the one sentence says (divergent design)

Prior pruning grep: no matches found for [terminal entry, by hand, main checkout, untracked] in `docs/decisions/*.md` "Pruned candidates" sections.

#### Candidates

0. As main has it: no sentence. The refusal is retried and named in the final message.
1. The answer's words and no more: the cycle files a terminal entry by hand, naming the refused paths.
2. As 1, with the trigger (the gate's two refusal lines, quoted), the retry kept, and one entry at a time (an open one is rewritten, not doubled).
3. As 2, with what the paste may do: it moves the files aside, deletes nothing and moves nothing git tracks; the paths are named as the gate printed them.
4. As 3, with a fixed slug, so an open entry is found by name.
5. As 2 with no paste: the entry only names the paths, and the owner moves them as they see fit.
6. A pointer: "as Q-368 did", and no rule.
7. Half of item 1: keep the paste, drop the listing call.
8. Keep item 1's paragraph whole in a sibling file under `skills/dev-cycle/`, read only on that refusal.
9. A `you: fyi` entry in place of a terminal one.
10. The cycle moves the files itself.
11. The gate prints every file in the way and the filled-in paste. (Ideal if scope were free.)

Health check: 1 to 4 are one family that grows by a clause each (how much of criterion 2 the sentence keeps); 5, 6 and 9 change what the owner is given; 7 and 8 keep the mechanism in another form; 10 and 11 change who acts; 0 is the do-nothing end. Covered.

#### Constraints

- **Q1 (hard, the owner's answer to Q-380).** The listing call, the paste and the `main-checkout-files` entry are out, and what stands for item 1 is one sentence in step 7. success: a bats case finds the release paste as the skill's only `sh -c` line, finds neither `main-checkout-files` nor `DEF_WT` in the skill, and pins the sentence, which ends at its one full stop. (As first written. Since the revision at the end of this section the slug's name is in the sentence, and the case looks for `DEF_WT`, `held-DATE` and the two list words.)
- **Q2 (hard, the brief's criterion 2, the part the answer leaves standing).** "The paste moves nothing destructively", and the retry each iteration stays. success: the pinned sentence holds "the retry each iteration stays" and "deleting nothing".
- **Q3 (hard, the brief's criterion 7).** No new stop and no new `you: judgment` entry. success: the sentence names the route `you: terminal` and no other, and uses no word of stopping or waiting.
- **Q4 (hard, the brief's criterion 2 and the repo's code rule).** A path the gate printed is data. success: the skill's text holds no command with a place for a path (the first clause of Q1's test), and the sentence has the entry name each path "as the gate printed it", which `showpath` limits to letters, digits and `. _ / -`, or prints as a lone `?` (never to be pasted: the sentence says so since the confirming pass).
- **The brief's goal (soft).** "A few lines per item". (The matrix column is headed S2 for short: repo S2 itself is about agent dispatches and always-loaded context, which a skill's text is not; this sentence adds neither.)
- **repo S3 (soft).** One source of truth: the global grammar gives the entry its shape, and the sentence does not state it a second time.
- **repo S4 (soft).** Mechanical steps belong in tested scripts, not prose: the sentence states properties, not a procedure.
- **repo S10 (soft).** Spend the user's attention last; here, one entry at a time, so the owner is not asked twice for one refusal.
- **Q5 (soft).** The failure three review passes found in the paste (tracked content moved aside, which stops the next iteration) is not walked into by hand.

#### Match and prune

| # | Q1 | Q2 | Q3 | Q4 | S2 | S3 | S4 | S10 | Q5 | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | ⚠ | ~ | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | pruned: Q1 (the answer asks for the sentence) and the brief's signal |
| 1 | ✓ | ⚠ | ✓ | ~ | ✓ | ~ | ✓ | ✗ | ✗ | pruned: Q2 (nothing says the paste deletes nothing or that the retry stays) |
| 2 | ✓ | ⚠ | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | ✗ | pruned: Q2 (the retry is kept, the paste is unbounded) |
| 3 | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | survives |
| 4 | ~ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | survives: the answer names the slugged entry among what goes; a slug with another name would pass |
| 5 | ✓ | ✓ | ✓ | ✓ | ✓ | ⚠ | ✓ | ✗ | ✓ | survives (weak): a terminal entry with no block is outside the global grammar |
| 6 | ✓ | ⚠ | ✓ | ~ | ✓ | ~ | ~ | ~ | ✗ | pruned: Q2 (Q-368's `mv` took a whole folder, tracked files included had there been any, so the model does not bound the paste; Q5's ✗ is the same fact), and the skill is installed in repos that have no Q-368 |
| 7 | ⚠ | | | | | | | | | pruned: Q1 |
| 8 | ⚠ | | | | | | | | | pruned: Q1 (the mechanism the answer sent back, moved) |
| 9 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | survives (weak): an fyi is acknowledged with `seen`, and the merge still waits |
| 10 | ✓ | ✓ | ✓ | ✓ | | | | | | pruned: the cycle never writes in the main checkout (Invariants) |
| 11 | ⚠ | | | | | | | | | pruned: the gate's scripts, out of scope; it is Idea 1 under "For the dev cycle" |

#### Tradeoff matrix

| Approach | Effort | Risk | Coverage | Key downside |
|---|---|---|---|---|
| 3 the sentence with the paste's limits | 7 lines of skill text, 3 pins | low | 4/4 hard, 4/5 soft | Its limits are held by the cycle's care, not by a test |
| 4 as 3, with a slug | 7 lines, 4 pins | low | 3/4 hard and one partial, 4/5 soft | Keeps a named entry the answer listed among what goes |
| 5 names the paths, no paste | 5 lines | low to medium | 4/4 hard, 3/5 soft | The owner writes their own command, and the entry is not a valid terminal entry |
| 9 an fyi | 5 lines | medium | 4/4 hard, 4/5 soft | Nothing in it clears the refusal |

Falsifiable hypotheses:

- 3: If chosen, the next merge refused for files in the main checkout has one open terminal entry by the end of the iteration that sees the refusal, and lands in the iteration after the owner runs its paste; counter-evidence would be the refusal named only in a final message for a second iteration, two open entries for one refusal, or a paste that deleted a file or left a tracked change.
- 4: the same, and no iteration fails to find the open entry by its slug.
- 5: If chosen, the owner clears the files within a day of the entry; counter-evidence would be the entry open after two days, as the silent retry was.
- 9: the same as 5, and the owner does not answer `seen` with the files still in place.

Stress tests:

- *Boring alternative* (candidate 1, the answer's own words). It is one line shorter than 3 and is what the owner literally asked for. What it leaves out is what the brief's criterion 2 said of any paste ("moves nothing destructively"), which the answer did not withdraw, and the one-at-a-time rule without which each iteration's refusal files another entry (the gate names one file per run, in no fixed order, so two iterations can print two different paths for one folder). Those two clauses are the difference, and they are properties of the entry, not steps.
- *Invert the thesis* (for 5: let the owner decide what to do with their files). What survives: they still decide, by running the paste or not, and nothing is deleted, so the files' fate stays open. A terminal entry without its block is the half-entry the global instructions rule out.
- *Failure-driven* (for 3: what can a hand-written paste do that the tested one could not?). (a) Move a tracked directory the gate's refusal miscalls untracked (Design choice 4's finding): the sentence says the paste moves nothing git tracks. (b) Be broken into lines by a terminal and run a fragment (FP-179, and this branch's FP-192): nothing in a sentence prevents it; Q-368's paste was one short `mv` with no path that is also a command, and a hand-written paste of that size is the practice so far. Recorded as a residual below, with a revisit trigger. (c) Name a path the gate printed as `?`: the entry cannot name it, and says so in words (the first sentence left this to the hand; since the confirming pass it says the `?` never goes into the paste).
- *Revealed preferences*: the one time this happened, an iteration wrote Q-368 by hand, unprompted, three days in. The owner ran it the same day. So the entry works when it exists; the sentence's job is to make it exist in the first iteration.

#### Decision

```
┌─ DECISION: what the one sentence that stands for item 1 says ───────────┐
│ 4 candidates survived step-3 pruning · scored on the step-4 axes        │
└──────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                        effort      risk     coverage      key downside
  ───  ──────────────────────────────  ──────────  ───────  ────────────  ───────────────────────────────
   3 ★ sentence with the paste's       ● 7 lines   ● low    ● 4/4 hard    ◐ limits kept by care, not a test
       limits
   4   as 3, with a slug               ● 7 lines   ● low    ◐ 3/4 hard    ◐ keeps a named entry
   5   names the paths, no paste       ● 5 lines   ◐ med    ● 4/4 hard    ○ not a valid terminal entry
   9   an fyi                          ● 5 lines   ◐ med    ● 4/4 hard    ○ clears nothing

╭─ [3] sentence with the paste's limits   ★ recommended ───────────────────╮
│ effort    7 lines of skill text, 3 pins     risk   low                   │
│ coverage  4/4 hard · 4/5 soft                                            │
│ hypothesis  If chosen, the next such refusal has one open terminal entry │
│             in the iteration that sees it, and the merge lands in the    │
│             iteration after its paste runs; counter-evidence = a second  │
│             silent retry, two open entries, a file deleted or a tracked  │
│             change left.                                                 │
│ stress-tests applied                                                     │
│   · Boring alternative → the answer's bare words drop "nothing deleted" │
│   · Invert the thesis → an entry with no paste is not a terminal entry  │
│   · Failure-driven → "nothing git tracks"; a broken copy is a residual  │
│   · Revealed preferences → Q-368 worked once it existed                 │
│ key downside  the paste's limits rest on the cycle's care (mitig.: the  │
│               owner reads the entry before running it; the tested       │
│               script is Idea 1)                                          │
╰──────────────────────────────────────────────────────────────────────────╯

▶ recommend [3] sentence with the paste's limits · confidence 85% · runner-up [4], axis = an entry found by name vs the answer's list of what goes
```

**Path A.** One sentence, where item 1's paragraph stood: when `--merge`, with or without `--approved`, refuses with either of the gate's two lines for a file in the way, the retry each iteration stays, and the cycle files by hand one `you: terminal` entry that names each refused path as the gate printed it and each brief that waits, its one paste moving those files aside, deleting nothing and moving nothing git tracks, an open such entry being rewritten only when it does not yet name them, and never joined by a second. Why: it is the only survivor that meets all four hard constraints and the answer's list of what goes; every clause beyond the answer's own words is a property the brief's criterion 2 or three review passes put there, and none is a procedure.

See alternatives considered → Pruned candidates below.

**Pruned candidates and why.** `[0]`: the answer asks for the sentence. `[1]`, `[2]`: nothing bounds the paste. `[4]`: a named entry, which the answer lists among what goes; an open entry of this kind is one of the few open `you: terminal` entries in `docs/working/questions.md`, found by reading its index. `[5]`: a terminal entry with no block. `[6]`: Q-368's own paste took a whole folder (Q2); a pointer other repos cannot follow. `[7]`, `[8]`: the mechanism, kept. `[9]`: clears nothing. `[10]`: the cycle writing in the main checkout. `[11]`: the gate's scripts. Prior pruning grep: no matches found.

**Stress-test mitigations.** How to read: *Failure-driven* mitigation — added "and moving nothing git tracks" to the sentence, after the move showed a hand-written paste meets the same miscalled directory the tested one did.

**Consequences.** Easier: the skill is 49 lines and 5.8 KB shorter than at d6a45169 (1296 lines and 103,260 bytes there; 1247 and 97,440 at f1cc0712, the commit that made the change; the confirming pass's fixes add three lines, see "Review pass 4"), and holds no shell line of this unit's. Harder: how the entry is written is the iteration's judgment each time, as Q-368 was.

**Residual risks, stated.** (1) A hand-written paste is not tested: a copy broken into lines, or a paste that names something that is not the owner's, is caught only by the owner reading the entry. (2) The gate names one file per run, so an entry written from one refusal may clear one file of several; the iteration that writes it can look at the checkout (the cycle reads the main checkout, and never writes in it), and the entry is rewritten when the next refusal names a file it does not (and only then: the pre-mortem's fourth story is an entry rewritten every half hour). (3) A merge that replaces a tracked directory with a file cannot be cleared by any paste; the cycle sees that when it checks what git tracks, and the entry then has nothing to move for that path.

**Revisit triggers.** A second merge is refused for files in the main checkout (the third time in all): that is the signal to build Idea 1. A hand-written paste is reported to have moved or run something its entry did not name. Two open entries are found for one refusal.

**Revision after the confirming pass (2026-11-26): candidate 4, with three more limits on the paste.** The pass's API-consistency critic showed what the first decision had missed: `scripts/questions.sh check` refuses an entry heading without a slug (`scripts/questions.sh:396`), so a hand-filed entry has a slug whatever the sentence says. The choice was never slug or no slug. It was one fixed name, or a name each iteration makes up, and "never joined by a second" needs a key a later iteration can search for, as `image-lag` and `migrate-ID` have. That moves the decision from candidate 3 to its runner-up, 4. On the hard constraint the first decision scored 4 as partial (Q1, the answer's list of what goes): the answer's words "the `main-checkout-files` entry" are read here as the paragraph of rules that entry had (when it is left, when rewritten, what it lists, what it does with a tracked line), all of which stay out. What is back is the name, three words. The marker says so to the owner in plain words, since it departs from the first reading.

The security critic and the fact-check (F3 above) found the paste's two limits too few for what three earlier passes had already met. The sentence now also says: a path the gate printed as `?` is named in words and never pasted (`?` is a glob in the owner's shell); each path is in single quotes; nothing is overwritten; and nothing that lies behind a link is moved (FP-193: the gate's test follows a linked parent directory, so its refusal can name a file outside the checkout). Each is a property a reader of the entry can check, not a procedure. Two things the critic also named stay with the hand that writes the paste, as residual risks: a path whose first character is `-` (the repo's code rule asks for `./` or `--` before a path; the sentence does not repeat it), and a paste whose `cd` fails on the host (Q-368 used full paths and no `cd`).

### Other choices in dispatch 3 (fewer than three viable options)

- **Where the sentence sits.** A paragraph of its own where item 1's paragraph stood, after "How it was reviewed" and before the `refuse state` paragraph, with both arms of step 7 put back to main's words. The alternative (a clause inside each arm, as the two cross-references were) says it twice.
- **The two bats cases that ran the shell lines** go with the lines: a test of text the skill no longer holds cannot pass. Their fixtures and the break sweep are in history at d6a45169 for the unit that builds the script.
- **What the remaining case pins for item 1.** The sentence; that the release paste is the only line of the skill holding a backtick and then `sh -c`, and that the removed mechanism's names are gone (`DEF_WT`, `held-DATE`, the two list words; the answer's decision, held against regrowth; the slug's name is not among them since the revision above); and the gate's two refusal strings in `scripts/build-loop.sh`. Pass 3 had dropped that last pin because the listing case held the whole loop; with that case gone the pin comes back.
- **The four failure-pattern entries stay** (FP-192 to FP-195). Three are about the paste and the listing call, which no longer ship; each records a cause the script's unit would otherwise meet again (a broken copy running a named file, a test that follows a linked parent, tracked content taken for the owner's). FP-194 is about item 3 and still describes the branch.
- **The earlier design records stay** in this doc and in the pre-mortem, marked as not built, for the same reason.
- **Whether to merge main.** Yes, before the change: main's own FP-191 collided with this branch's, which the gate's check for a new entry with "a number no other entry has" would refuse.
- **The review pass's shape.** The answer asks for "one confirming review pass". pr-prep's step 3d defines that pass: the code-review skill over the whole diff against main, without the loop-pass flag. The loop's cap of three was reached at d6a45169 and its gate asks for the owner's word before a fourth iteration; the answer is that word, for one pass. Its header reads "Iteration 4 of 4".

### Plan (dispatch 3)

Approach: tests first (the remaining case's item-1 pins rewritten, the two shell cases removed), then the skill, then records; one commit for the change, one for the records.

1. `test:` and `feat:` together (the cases removed cannot fail first): rewrite item 1's pins, remove the two cases; the pin case fails on the missing sentence; then the skill edit turns it green.
2. Records: this section; the rubric's and the pre-mortem's notes; "For the dev cycle".
3. Verify: the three suites that pin the skill, `scripts/hermeticity-lint --root .`, `bash scripts/lib/migrations.sh check`, `scripts/confine-tests.sh --probe`, mutation checks of the new assertions, `scripts/health-check.sh` (output to a file).
4. pr-prep step 0 and its failure-pattern advisory; the one confirming pass; fixes; the marker.

Test specification (the gaps, by hand, as before):

| Test case | Expected behavior | Level | Diagnostic expectation |
|---|---|---|---|
| G9 the sentence is in step 7 | its three phrases, ending at the full stop before the `refuse state` paragraph | unit | the missing phrase |
| G10 the mechanism is gone | one line in the skill holding a backtick and then `sh -c` (the release paste); no `DEF_WT`, `held-DATE`, `':ADDED'` or `':PATH:PATH'` | unit | the line or the name found |
| G11 the quoted refusals are the gate's | both strings are in `scripts/build-loop.sh` | unit | the string no longer printed |
| G12 items 2 to 4 and the riders are untouched | every pin of theirs from d6a45169 passes unchanged | characterization | the missing phrase |
| G13 no fingerprint moved | `convention-migrations.bats` and `migrations.sh check` pass | characterization | the fingerprint line |

Failure modes considered:

| Failure mode | Guard |
|---|---|
| The removal takes a neighbouring sentence with it (the `refuse state` paragraph, or an arm's words) | G9 pins the sentence up to the next paragraph's first words; the two arms are compared with main's text (`git diff refs/heads/main` shows no line of theirs) |
| A later edit grows the paragraph back into a mechanism | G10 |
| The sentence quotes a refusal the gate no longer prints | G11 |
| The merge of main dropped or doubled a failure-pattern entry | `grep -o` of the entry numbers shows FP-191 to FP-195 once each |

`/pre-mortem`: not triggered for this dispatch (the change removes text and two tests, and adds one sentence; no enforcement file by `hooks/live-verify-gate.sh`'s patterns). `/architecture-review`: not triggered.

## Review pass 4 (2026-11-26): the confirming pass the owner's answer asked for

Iteration 4 of 4: the whole branch against main at fecbf318, run as the code-review skill's final pass. Three fact-check replicates on one brief (46, 34 and 36 claims), merged by the most severe verdict: nothing Incorrect about what the skill or the test does; 6 Incorrect and 8 Mostly accurate on records, comments and commit messages; 1 Unverifiable; about 50 clusters, 5 with differing verdicts. Then the security, performance and API-consistency critics and the tech-debt triage in parallel, with a self-eval of the skill beside them (1 Medium, 3 Inconsistent, 1 Low, 3 Minor, 5 Informational, 6 triage items), then one fact-check of the five claims the critics submitted (4 Verified by execution, 1 Mostly accurate). Rubric: `docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md`, rows R1, A33 to A50 and C64 to C83.

**The pass was not clean.** It found one red and eighteen ambers. The red is an amber the review's escalation rule raised a tier, because two sources named the same thing and one of them was a fact-check Incorrect: the sentence told the cycle to name each refused path "as the gate printed it" and to move "those files", and the gate prints a lone `?` for any path with a character outside its set, which is a glob in the owner's shell. Six ambers are in the skill's text, four in the test's comments and pins, eight in the records (this doc, the pre-mortem, the rubric, three commit messages). All are closed in the commit that records this pass. No review pass has read that commit: the owner's answer gave one pass.

What the fix commit changed in the skill, by finding:

- **The one sentence** (R1, A33, A35; security 1, API-consistency 1, the fact-check's F3, the self-eval's item 1). It now reads: the cycle files by hand one `you: terminal` entry, slug `main-checkout-files`, that names each refused path as the gate printed it (one it printed as `?`: in words, never in the paste) and each brief that waits, its one paste moving those files aside, each path in single quotes, deleting and overwriting nothing and moving nothing that git tracks or that lies behind a link, an open such entry being rewritten only when it does not yet name them, and never joined by a second. Design choice 5's revision says why the slug's name is back and why each added limit is a property and not a procedure. It is still one sentence; it grew from 7 lines to 9.
- **Two things about the paste stay with the hand that writes it** (A34, acknowledged with an override-log row): `./` or `--` before a path whose first character is `-`, and what happens when a `cd` fails on the host. Revisit trigger: a hand-written paste reported to have moved or run something its entry did not name, or a third refusal (then Idea 1).
- **The read-back before a release entry closes covers `image-off-main` entries too** (A36; API-consistency 2). Asks are shown in both kinds of entry, and the read-back named only `image-lag`, so replies left with an `image-off-main` answer were never copied into the watches.
- **A rider has a key** (A37, C71; API-consistency 3 and 6). The criterion a loop receives says "on a line `Rider left out: IDEA`", IDEA being the Idea's title or its first words with no `;`, the same on the In flight line; step 6 searches for the line that names the rider.
- **The `unread` summary, a third time** (A38; the fact-check's F9). This is the sentence pass 2 (A13) and pass 3 (A22) reworded: a re-fire. The deeper read: the summary words stood in for the gate's lines, and any stand-in misstates some form of them (here, a rubric the gate read and found no table in is not one it "could not read"). Now the lines' own clauses come first and the summary follows them: "their own clauses, then "so no review record is committed that the gate could use"", with "(with or without `superseded` ones)" for what "alone" means.
- **The grep matches the `## Closed` heading whole** (C70; API-consistency 5), as `scripts/questions.sh:460` reads it. The cut at that line is still the reader's.

In the test: the item-1 pins hold the new sentence, and the names held absent are `DEF_WT`, `held-DATE` and the two list words (the slug is back; `held-` alone was a broad fragment: tech-debt 5). The pin on the other item shape is a fixed-string search of the whole file (A43: the line-anchored one could not trip). Three comments say what their pins see (A42, A49, A50). The grep fixture holds a line that only starts like the heading.

In the records: the figures and citations the fact-check corrected (A39 to A41, A45, A46, A48), the pre-mortem's note (A44), the rubric's note beside A25 (A47), "What item 1 leaves out" marked as of d6a45169 (tech-debt 6), one override-log row that supersedes the seven rows about the removed paste and listing call (tech-debt 1: two of them were Won't-Fix rows that would have suppressed the same finding in a review of the tested script), and the self-eval, replaced by the one run in this pass.

Mutation checks of the changed assertions, in a throwaway copy of the tree: the other item shape shown mid-line; the grep's cut unanchored; the `image-off-main` read-back dropped; the `?` clause dropped; the slug dropped; a removed name back; the `unread` summary replacing the clauses again; the rider key dropped from the criterion. Each failed the case. Before the pass, six mutations of the first version's assertions (a second `sh -c` line, the slug back, "deleting nothing" dropped, a second sentence added, the gate's string changed, the retry clause dropped) each failed it too.

One failure pattern recorded for the red (FP-196: a sanitiser's placeholder character that is itself special to a shell). Declined, each with a row in `docs/reviews/override-log.md`: the quoted `rubric` lines beside the new review line (security 2; Idea 7); riders not named in a gate-code brief's merge entry (security 3); the skill's size (performance 1; C18's 110 KB trigger stands); the grep printing closed watches' asks (performance 3); riders on an In flight line the Rules remove (API-consistency 4); the hold rule's one-sided exclusion (API-consistency 7); an answered ask kept until its watch closes, the long xargs sentence and the unnamed search command (the self-eval's items 2, 3 and 5); a NUL byte in a list of names (a residue of the submitted-claims check). Matched a settled row and not triaged again: the fallback wakeup's cost (C7) and the wording pins (C17). Deferred as before: no step collects a merged unit's follow-ups (C60), which is why the marker asks the cycle to file Idea 1.

Not covered by any agent of this pass: what an agent writes when it follows the one sentence by hand (nothing can test it); a non-GNU xargs; what a check mode does with a name that starts with `-`.

Size after pass 4's fixes: the skill is 1250 lines and 97,812 bytes (96 lines and 8.0 KB over main, about 2,000 tokens per iteration at four bytes a token; 46 lines and 5.4 KB under d6a45169); pr-prep's step 1a count is 221 changed lines outside `docs/` against main (460 at d6a45169; the entry cap is about 400). Review cost for pass 4: about 1.23 million tokens over nine agent runs (three fact-check replicates at 178k to 188k, security 129k, performance 95k, API-consistency 136k, tech-debt 114k, self-eval 100k, submitted claims 100k). The loop in all: about 4.2 million tokens over 28 agent runs.

Loop outcome: the cap of three was reached at d6a45169; the owner's answer to Q-380 gave a fourth pass, which found 1 Must Fix (fixed) and 18 Must Address (16 fixed, 1 fixed beside a commit message that cannot be edited, 1 acknowledged with a revisit trigger). Across the four passes the ambers ran 10, 8, 14, 18. Of this pass's eighteen, six and the red are in the skill's text (three of the six, and the red, in the one sentence), and twelve are in the test's comments and pins and in the records. The last fixes are in a commit no review pass has read.

After the fix commit (0857d3d8): the fix-drift check (`scripts/lite-review.py --range fecbf318..0857d3d8 --mode fix-drift`) returned no finding; the gate's own advisory check of the branch (`scripts/build-loop.sh --check`) prints `ok` and reads the rubric as "1 red and 50 amber rows, none open". Verification at that commit: `scripts/run-tests.sh test/scripts/build-loop-orchestrator.bats test/scripts/convention-migrations.bats test/questions-doc.bats` (125 ok; 127 at d6a45169, the difference being the two cases that ran the removed shell lines); `scripts/hermeticity-lint --root .` (exit 0); `bash scripts/lib/migrations.sh check` (exit 0, no output); `scripts/confine-tests.sh --probe` exits 3, its first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.", so the suites ran through `scripts/run-tests.sh` with the hermeticity lint, as the brief allows. `scripts/health-check.sh` passed (exit 0) at f1cc0712, before the pass; its run on the final tree is reported in the loop's marker, since this doc is part of the tree it checks.

The brief's status line already reads `done` on this branch (commit c167b1f0 of the second dispatch set it; main's copy reads `open` until the merge), so this dispatch's final change does not touch it.

← carried from RPI: the Path A decisions that still stand (the release list is a line shape in `docs/working/watching.md`; a rider is found and sized by its Idea's own words), Design choice 5 as revised (one sentence for item 1, with a slug and five limits on the paste), and the invariants: no fingerprinted shape changes, the cycle writes nothing in the main checkout, a path the gate printed is data.

## Rollback

`git revert -m 1 <this branch's merge commit>` on main undoes all of it: the change is text in `skills/dev-cycle/SKILL.md` and one bats case, with no schema, data or flag. The image carries the skill, so the revert is live at the next release (`devcontainer-config/install.sh`, through the release entry's paste), as the change itself is. If a hand-written terminal entry for files in the main checkout or an `**At the next release:**` line was written before the revert, each is plain text in the cycle's own files and stays valid: the entry is answered `done` by the owner, the line is ignored by the older skill.

## For the dev cycle

- **Item 3's first line** (the cycle writes it; this loop does not edit `docs/working/watching.md`). Add to watch Q-167 (post-install host checks), as one list item in its body:
  `- **At the next release:** right after the install and before any probe, send back three lines: the bless output's "Verified live:" and "Next:" lines, and the "Blessed config" line of "cc-isolated --list". To catch the first two, add " 2>&1 | tee install.log" after the paste's closing quote and then run "grep -E 'Verified live:|^Next:' install.log".`
  [assumed: that the installer still prints those lines and runs unchanged with its output piped; Q-167's own note of 2026-11-19 proposed the `tee`. The cycle should word the ask from the watch as it stands when it writes the line.]
- **`docs/dev-cycle.md`** (the owner's file; not edited). Its Policy bullet says "a conflict is filed as stopped, and an environment refusal is retried." After this change an environment refusal for untracked files in the main checkout is retried **and** filed, by hand, as one terminal entry. Its Never-line bullet says "The release entry (`image-lag`) flags self-merged subjects, and reviewing it is the check on those"; that stays true, and the entry now also lists what watches ask for at the release.
- **No guide restates a changed rule** (`rg` over `guides/`, `README.md` and `workflows/` for the release entry, merge entries, riders, the wakeup and list passing found only `guides/cross-project-board.md:90`, on how an answer is read, which is unchanged).
- **Roadmap Ideas this unit builds**, for step 6 to remove once it merges: "Step 6 stages a closed brief after its `Applied:` edit"; "Give the skill a portable way to pass a list of names to a check"; and the wakeup half of "Say what a fallback wakeup does, and keep corrected trigger evidence" (its other half was built in 804bb02e, so the Idea is then finished).
- **Ideas for the roadmap** (none is this brief's: the gate's scripts, the global instructions, or a step this unit does not own). Idea 1 is the one the owner's answer to Q-380 names; the others come from the review passes. The numbers are the ones the rubric, the override log and the earlier sections of this doc cite, so Ideas 4 and 5, which fell away with item 1's paragraph, keep their places.
  1. *A tested script for a merge refused for files in the main checkout* (the answer to Q-380: "a roadmap Idea for a tested script in its own unit"). Today the skill has the cycle write that terminal entry by hand, in one sentence of step 7 (slug `main-checkout-files`). The unit would have the gate do the mechanical part. (a) `land()` returns at the first file in the way (`scripts/build-loop.sh:1836-1846`); if it printed every one, on a line each, an entry could name them all at once. (b) One mode could print the filled-in paste, tested in bats as a script, not as a line of prose. (c) Its test for an added path (`:1838`) refuses a merge that turns a tracked directory into a file and calls the directory "untracked or ignored"; such a merge cannot land through the gate while a worktree has the default branch checked out. Signals: the refusals of 2026-11-20 and 2026-11-21; pass 2's fact-check reproduced (c) with the real `--merge` (path lines `A d` and `D d/x`). Starting material, all on this branch's history at d6a45169: the listing call and the paste, each one line of the skill there; their two bats cases, with a break sweep and a real-repository fixture; Design choices 2 and 4 above; `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`; and FP-192, FP-193 and FP-195 in `docs/failure-patterns.md`. Trigger to build it (Design choice 5): a third such refusal.
  2. `scripts/questions.sh index` drops every line after a stray `<!-- index:start -->` with no end marker (the awk at `scripts/questions.sh:523-527`). Signal: the security critic ran it in pass 2 (a watches file) and pass 3 (a questions file). It could refuse a second start marker instead.
  3. `scripts/questions.sh check` does not know the `- **At the next release:**` line: a misspelt one, or one under `## Closed`, is skipped in silence. Signal: pass 1's triage.
  4. (Fell away in dispatch 3.) An exception clause in the global instructions for the `main-checkout-files` entry's separate paste: that entry is gone, and a hand-written terminal entry follows the global rule as it stands.
  5. (Fell away in dispatch 3.) A sibling file for the paragraph on a merge refused for files in the main checkout: the paragraph is one sentence now.
  6. No step of the skill reads a merged unit's research doc for what it leaves the cycle (a section like this one: a watch's line, Ideas, sentences in the owner's doc). Step 4's drift check and the weekly digest read a research doc for a design decision, and step 6 now searches one for a rider left out; none collects follow-ups. Signal: pass 3's triage, and its submitted claim checked by the fact-check. Until a step does, this section reaches the cycle only if the session that collects this brief reads it.
  7. The merge entry quotes the gate's `--check` lines as printed, `rubric` lines among them, and an `open` line carries a rubric's Status cell. This unit holds its own `**How it was reviewed:**` line to the rule for subjects (a clause holding the four characters that open an HTML comment is withheld); whether the quoted lines beside it need the same rule was not checked here. Signal: security 1 of pass 3. [assumed: that the gate does not already strip such text from a Status cell; the critic's run wrote the cell's text into an entry by hand]
- **Left out of item 1**: a merge refused for a modified tracked file in the main checkout still gets no entry (the sentence names only the two refusals for a file in the way), because the iteration's own land is refused for the same state and nothing it files can land (see "What item 1 leaves out" above). If the owner wants that case to reach them outside the final message, it is a change to the gate's land, not to the skill.
- **A leftover from Q-368**: `/workspace/.worktrees/fact-check-output-2026-11-23` is still there (seen in a directory listing on 2026-11-25). It is the owner's to delete; nothing reads it.

## Gotchas

- The gate names one file per refusal, in no fixed order, so an entry written from one refusal line alone may clear one file of several (Design choice 5's second residual).
- `xargs` hides the command's exit status behind 123.
- `git mv` stages a file as the index holds it: an edit made to the working copy before or after the move is not staged by it.
- The orchestrator suite counts `--force` in the skill (exactly two) and takes the release paste as the only line matching ``   `sh -c '…'` ``; since dispatch 3 this unit's case also holds it to be the skill's only `sh -c` line of any shape.
- A test that types into an interactive bash must point `HISTFILE` at `/dev/null` and have its own `HOME`: with `HISTFILE` only unset, bash writes `$HOME/.bash_history` (seen in review pass 2; FP-180's own fix rests on the suite's `HOME`).
- (Before dispatch 3 only; both lines are in history at d6a45169.) The listing call and the paste each carried their own copy of the list-cutting and parent-walking idiom, and differed on purpose inside the walk (the call kept the highest link or non-directory the merge does not delete, the paste the highest link).
- A second loop that appends to `docs/failure-patterns.md` takes the same next number: this branch's FP-191 to FP-194 met main's FP-191 and became FP-192 to FP-195 in the merge (dispatch 3). Numbers in older commit messages are the old ones.

Failure-pattern grep: FP-177, FP-178, FP-179, FP-180, FP-184, FP-192, FP-193, FP-194, FP-195 (see Prior failures section)

## Prior failures

Keywords: `dev-cycle|paste|untracked|xargs|mapfile|wakeup|rides-with|release-entry|rubric-none|terminal-entry|git-mv|staged-without|line-shape|watch`, case-insensitive, over `docs/failure-patterns.md`.

- **FP-177** (identity check read git config only): not this area's mechanism; no bearing beyond "the skill's text decides what every run does".
- **FP-178** (the release paste pinned a commit the cycle's own land moved main past): a paste must hold only values that are still true when the owner runs it. Item 1's paste holds paths, a date and a directory; a file gone by then prints `not there`.
- **FP-179** (a one-line host paste broken into lines ran the installer after its own refusal, three shapes in a row): the reason for the single list argument, the argument count and test G4.
- **FP-180** (a test that typed into an interactive bash overwrote the caller's history file): G4's typed runs set `HISTFILE=/dev/null` (at first they unset it, which is not enough: see Gotchas).
- **FP-184** (a missing questions file read as "nothing open" although `watching.md` held a watch): item 3 reads `watching.md` directly and treats a file it cannot read as "not read", never as an empty list.

Dispatch 3 ran the lookup again (keywords `dev-cycle|terminal-entry|untracked|main-checkout|by-hand|paste|listing|tracked-directory|withheld`), and it also returns this branch's own four entries:

- **FP-192** (a one-line paste broken before a path argument ran the named file), **FP-193** (an existence test followed a linked parent directory, so the paste was handed a file outside the checkout) and **FP-195** (a tracked directory the gate refuses as untracked went into the paste): the three ways the tested paste went wrong before review caught each. They are why the one sentence bounds a hand-written paste ("deleting nothing and moving nothing git tracks") and why Design choice 5 records a broken copy as a residual risk. They are the priors for Idea 1's unit.
- **FP-194** (the withheld rule covered text copied out of a watch but not the owner's reply copied back): item 3's, still on the branch.

The confirming pass added **FP-196** (the gate prints a lone `?` for a path outside its safe characters, and prose that has an agent copy "the path as printed" into a paste hands the owner's shell a glob): the red of "Review pass 4".

## Files read

Last verified: 2026-11-26

skills/dev-cycle/SKILL.md
docs/constraints.md
docs/dev-cycle.md
docs/failure-patterns.md
docs/roadmap.md
docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md
docs/working/research-2026-11-25-roadmap-ideas-audit.md
docs/working/research-2026-11-25-guides-pasted-examples.md
docs/working/watching.md
docs/working/questions-archive.md
docs/working/questions.md
docs/working/idea-log.md
docs/working/cycles/cycle-2026-11-10.md
guides/convention-changes.md
workflows/research-plan-implement.md
workflows/divergent-design.md
workflows/pr-prep.md
workflows/review-fix-loop.md
docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md
docs/reviews/self-eval-dev-cycle.md
scripts/build-loop.sh
scripts/d6.sh
scripts/questions.sh
scripts/lib/migrations.sh
scripts/lib/rubric-check.sh
scripts/lib/dev-cycle-read.sh
hooks/live-verify-gate.sh
test/scripts/build-loop-orchestrator.bats
test/scripts/build-loop-merge.bats
test/scripts/build-loop-free.bats
test/scripts/build-loop-health-prep.bats
test/scripts/convention-migrations.bats
test/questions-doc.bats
