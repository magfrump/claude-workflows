# Research: recovering when the main checkout holds tracked edits the cycle did not mean to leave

Date: 2026-12-01
Brief: `docs/working/briefs/2026-12-01-main-checkout-leftover-recovery.md`
Read at: the default branch's commit 1ef814888510a6e62d9fe8893a2b0516d8ef6fbc (every file below is quoted as it stands there)
Kind: research only; no code, test, skill, workflow, instruction file or roadmap line changes here.

## The question

The dev cycle works in its own worktree and only reads the main checkout (`/workspace`, which the dev-cycle skill calls MAIN_WT). On 2026-12-02 a retried iteration start failed at `git worktree add` (the branch name was taken), and the commands chained after it with `;` ran in the main checkout instead: `questions.sh archive` moved three answered questions (Q-388, Q-389, Q-390) between the two questions files there. When the next iteration tried to land its own branch, `build-loop.sh --land-cycle` refused because the main checkout had tracked edits. The auto-mode permission classifier then refused `git checkout HEAD -- FILES` as destructive, and the owner, on a phone, could not paste a terminal command; it took their explicit word in the session. The record is line 222 (step 0 of the `## Iteration 2026-12-02-0130` block, heading at line 216) of `docs/working/cycles/cycle-2026-12-01.md`; the land's refusal and the owner being on a phone come from the brief (its Motive section), not the record.

The owner asked for this circumstance to be recoverable, and expects a crashed session to leave the same state. This doc lists how such edits arrive, compares five designs, and recommends one.

## What the code does today

**The land.** `--land-cycle` (function `land_cycle`, `scripts/build-loop.sh` lines 2751 to 2783, comment from 2748) checks the cycle branch, the `--main` commit, the index, ancestry, conflicts, the cycle rules and the cycle record, and then calls `land cycle`. The function `land` (lines 1789 to 1871, header comment from 1771) is shared with `--merge`, the path every build loop's self-merge and every approved merge takes. When the default branch is checked out in a worktree (the main checkout, in the normal case), `land` moves it with `git merge --ff-only` run in that worktree (line 1867). Before writing anything it refuses when that worktree "has a tracked change, or git status failed or warned there" (lines 1840 to 1841, `git status --porcelain=v1 -z --untracked-files=no`, refused when the output is not empty). It also refuses an untracked or ignored file at a path the merge adds (lines 1842 to 1853). When no worktree has the default branch checked out, `land` moves the branch with `git update-ref` instead (line 1861) and never looks at the main checkout.

So tracked edits in the main checkout, while it has `main` checked out, block not only the cycle's own land but every merge: the dev-cycle skill retries a merge refused for "MAIN_WT's state" each iteration (skill lines 855 to 857 for self-merges, 957 to 958 for approved merges).

**The stop.** Step 9's land in `skills/dev-cycle/SKILL.md` (lines 1165 to 1169) says: while MAIN_WT has main checked out, the land fast-forwards it, and it refuses while MAIN_WT has tracked edits or is mid-merge, "a stop, which the final message explains". The Rules (lines 74 to 79) say a stop before the land lands no record, so the next iteration starts again from the same `Main at:` commit, and a stop whose step names no question entry goes into one agent work item and the final message. Nothing at step 0 checks the main checkout's tracked files (`--state`, header at lines 146 to 157, checks the caller's environment and the repository state, not the checkout's files), so each later iteration does its whole run and stops again at step 9 until someone cleans the checkout.

**Where the cycle's commands run.** The Rules (skill lines 55 to 58) say every `build-loop.sh`, `dev-cycle.sh` and `questions.sh` call runs through `scripts/d6.sh` from the iteration's worktree, with three exceptions that run from the main checkout (step 0's `--state` and `--main-log`, and step 0.3's `--worktree-base`) and one from step 7's own merge checkout (a `build-loop.sh` self-merge). So `questions.sh` and `dev-cycle.sh` never legitimately run from the main checkout. `d6.sh` (61 lines) runs the root-owned image copy of the named script and checks the image files and the default branch name; it does not check which checkout the caller is in. `questions.sh` writes to the checkout it is run from (`PROJECT_ROOT` from `git -C "$PWD" rev-parse --show-toplevel`, `scripts/questions.sh` line 96). Its `archive` mode (lines 559 to 580) reads no clock: given the same questions files it writes the same bytes.

**Prior art.** For a merge refused because of untracked files in the main checkout, the skill (lines 909 to 917) has the cycle file one hand-written `you: terminal` entry, slug `main-checkout-files`, whose paste moves those files aside, "deleting and overwriting nothing". The roadmap also holds an Idea for a tested script that prints that paste (`docs/roadmap.md` line 286), and a Now item to keep the orchestrator's shell out of the iteration's worktree (line 137), which is a neighbouring slip: the orchestrator's shell sitting in a directory other than the one the next command assumes.

**Git's own fast-forward.** A probe in a scratch repository (git 2.39.5, the sandbox's) confirmed two behaviours the designs below rely on: `git merge --ff-only` succeeds with an unstaged edit at a path the merge does not change, and carries the edit through; it refuses ("Your local changes to the following files would be overwritten") with an unstaged edit at a path the merge does change, even when the edited bytes already equal the merge's version.

## How tracked edits reach the main checkout

1. **A command that falls through to it.** A `cd WT && ...` that fails stops the chain, but `;` does not, and a failed `worktree add` leaves no WT to `cd` into: the 2026-12-02 case. Other forms: a Write or Edit call given the main checkout's absolute path instead of WT's, or a script started from the shell's lagging directory (the roadmap item at line 137 describes that lag).
2. **A crashed or killed session mid-command.** The cycle never writes in the main checkout on purpose, so a crash leaves edits there only when the command it interrupted was itself running there: either a fall-through (case 1) cut short, or the land's own `git merge --ff-only` killed part way, which can leave some files at the new commit's bytes, the index and HEAD at the old commit, and a stale `index.lock`.
3. **The owner's own work.** The owner or a session they run edits files in `/workspace` while it has `main` checked out.
4. **Another session's work.** A second Claude Code session sharing the uid edits files there (the memory notes say other sessions do work in, and even switch the branch of, `/workspace`).

**What the cycle can tell apart from the edits alone.** It can recognise edits that are byte-for-byte what a deterministic cycle script would write from HEAD's files: a full fall-through of `questions.sh archive` (or `index`, or `init`) is reproducible, because those modes read no clock. It can also recognise bytes already stored in git, such as a file equal to its blob in the commit being landed (a killed fast-forward, or a Write slip the cycle then redid correctly in WT). Restoring either kind loses nothing, because the bytes are recoverable from git.

**What it never can.** A working-tree diff carries no author. Owner edits, another session's edits, a partial fall-through that stopped at an arbitrary point, and a cycle slip whose bytes were never stored anywhere all look the same. Nor can the cycle tell whether edits are still in use (a live session about to commit them). If the owner happened to run the same script by hand, the reproduction check would match and restoring would still lose nothing, since the land carries the same change.

## Divergent design

Seeded with `docs/constraints.md` at the commit above and the brief's own constraints: never discard work that is not the cycle's; say what each option costs the owner (constraint S10, "spend the user's attention last"); say whether it needs a permission the classifier refuses.

Prior pruning grep (`docs/decisions/*.md`, "Pruned candidates" sections, keywords stash, main checkout, main worktree, dirty, land, restore): no matches found that bear on this decision.

### Candidates

- **[A] Status quo.** Stop at step 9, explain it in the final message; the owner restores the files from a terminal.
- **[B] Refuse earlier.** `d6.sh` refuses `questions.sh` and `dev-cycle.sh` when the caller's checkout is the main worktree, so a fall-through of those scripts writes nothing.
- **[C] Restore what is provably reproducible.** Inside `land`, a tracked edit at a path the merge changes is restored to HEAD's bytes only when its current bytes are already recoverable: equal to that path's blob in the merge being landed, or to what the image's `questions.sh archive` produces from HEAD's questions files. Any other edit refuses as today.
- **[D] Set aside, then land.** Save the edits into git (a named stash, or better `git stash create` plus a ref of the cycle's own so the owner's `stash@{0}` is not shifted), restore the files, land, and name the saved ref in the final message.
- **[D2] Patch file under the orchestrator's directory.** `git diff` to a file, restore, land.
- **[E] Land without touching the main checkout.** Move `main` with `update-ref` even though the main checkout has it checked out and is dirty.
- **[E2] Land past edits the merge leaves alone.** Narrow `land`'s refusal from "any tracked change" to "a tracked change at a path the merge changes"; git's fast-forward carries the rest (the probe above).
- **[F] One-line owner answer.** Keep the stop, but file a `you: judgment` entry whose answer (`Q-NNN: [1]`, typed from a phone) lets the next iteration run a tested restore or set-aside mode.
- **[G] Detect early.** `--state` or step 0 refuses while the main checkout has tracked edits, so an iteration stops before doing its work.

### Pruned

- **[D2]** loses to [D] on the hard line "never discard": a patch in the scratchpad or `$TMPDIR` can be cleared by a reboot, and the restore after it is the same command the classifier refused.
- **[E]** fails "never discard" and constraint H2 (fail closed): with HEAD moved and the index and files left at the old commit, `git status` in `/workspace` shows the whole land reversed as staged changes, and a `git commit -a` there would revert it. Git's porcelain refuses this for a checked-out branch (`git branch -f`, a push to it) for this reason; plain `update-ref` does not, which is why `land` uses the fast-forward instead.
- **Switching or detaching `/workspace`'s HEAD** (generated, not in the brief): the skill forbids checking out or switching a branch in a checkout the cycle did not create.
- **[G]** is not recovery: it saves wasted iterations but still waits on the owner. It is kept as a one-line note: the recommended unit makes most of these cases land, so detecting them early is worth less.

### The survivors, per source and per cost

| Option | Fall-through of a cycle script | Write slip or killed fast-forward | Owner's or another session's edits |
|---|---|---|---|
| [A] status quo | stops | stops | stops |
| [B] refuse earlier | prevented (once in the image) | not covered | not covered |
| [C] restore reproducible | recovered | recovered if bytes are in git | stops (correctly) |
| [D] set aside | recovered | recovered | displaced into a saved ref |
| [E2] land past | only if paths do not overlap | only if paths do not overlap | carried, if paths do not overlap |
| [F] one-line answer | owner answers | owner answers | owner answers |

Cost to the owner, risk to work that is not the cycle's, and the classifier:

- **[A]**: a terminal paste each time, impossible from a phone; every merge waits meanwhile. No risk. Needs the restore command the classifier refused.
- **[B]**: nothing. No risk. No new command. Reaches the image only at the next release (the image-lag check at step 0.1).
- **[C]**: nothing; a `restored PATH` line in the final message. No loss: only bytes recoverable from git are overwritten. Residual: a session writing the same file between the check and the restore (a window of milliseconds) would lose that write. It runs inside the land call through `d6.sh`, a command the classifier already allows; it is not a way around the classifier, because the operation is shown to be non-destructive first, and the final message names each restore.
- **[D]**: a saved ref to inspect and drop each time (a new recurring chore, which S10 forbids), and the owner's or a live session's uncommitted work vanishes from their working tree mid-task. Nothing is lost. A raw `git stash` in `/workspace` may be refused by the classifier; inside the land call it would not be.
- **[E2]**: nothing; the edits stay where they are, on top of the new commit. No risk beyond what any land already does (files the merge changes move under a session working there). No new command.
- **[F]**: one line per occurrence instead of a paste; still waits, and needs a new answer-driven mode.

### Decision (Path A: one option set dominates)

[C] and [E2] dominate [D] and [F] on every axis but coverage of unattributable overlapping edits, and that is exactly the class where [D] displaces work the cycle cannot attribute. [C] alone would have recovered the 2026-12-02 case: the record says the two dirty questions files were what `questions.sh archive` wrote from a clean checkout at HEAD, which the reproduction matches byte for byte (the bytes themselves were not kept, so this rests on the record and on the archive reading no clock), and HEAD could not move meanwhile, because every merge refuses while the checkout is dirty. [B] is the cheap root-cause fix for the commonest arrival path, a dozen lines in `d6.sh`. [A] remains the behaviour for what is left: edits at a path the merge changes whose bytes git does not hold. Together they cost the owner nothing new, need no command the classifier refuses, and never overwrite bytes git does not hold.

Constraint check: H1 (gate code runs from the image) holds, since `land` and `d6.sh` run from the image copy; H2 holds, since every unmatched edit refuses as today and names its paths; H3 holds, since all of it is testable in hermetic bats cases with scratch repositories; S3 holds, since it reuses `land` and runs the image's own `questions.sh` rather than modelling the archive a second time; S8: a unit of roughly 150 lines of code and tests, one revert undoes it; S10: no new owner step.

## For the dev cycle

**Recommendation.** Make the land carry what it can prove safe and stop only on what it cannot. Inside `land` in `scripts/build-loop.sh`, used by both `--land-cycle` and `--merge`: tracked edits in the main checkout at paths the merge does not change are left alone and carried through the fast-forward; a tracked edit at a path the merge changes is restored to HEAD's bytes only when its bytes are already recoverable (equal to that path's blob in the merge being landed, or to what the image's `questions.sh archive` writes from HEAD's three questions files), with one `restored PATH` line each for the final message to quote; any other edit refuses as today, naming each path. Alongside, `d6.sh` refuses `questions.sh` and `dev-cycle.sh` when run from the main worktree, so the 2026-12-02 fall-through cannot write at all. The owner's and other sessions' edits are never moved or overwritten; the status-quo stop stays only for unattributable edits at a path the cycle is changing.

**The unit.** One brief, gate code, so it lands through a merge entry (owner review). Paths: `scripts/build-loop.sh` (`land` and its header text on `--merge` and `--land-cycle`), `scripts/d6.sh`, their bats files under `test/`, and `skills/dev-cycle/SKILL.md` step 9's sentence on the refusal plus the final message's `restored` lines. Tests: a land past a dirty unrelated path; a restore of a reproduced archive; a restore of bytes equal to the landed blob; a refusal for an unmatched edit at a changed path, naming it; a refusal when the index differs from HEAD at a changed path; `d6.sh` refusing `questions.sh` from the main worktree and allowing it from a linked worktree. It reaches the cycle at the next image release.

**Owner question (proposed for the cycle to file).** None is needed for the unit: the options left after it differ only for the residual case, and the unit keeps that case as it is. If the cycle wants the owner's view on that residual, it is one decision: when edits the cycle cannot attribute sit at a path it is changing, should it keep stopping, or set them aside and land?

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| [1] Keep stopping (tentative pick) | The land refuses and the final message names the paths | A terminal paste, rare after the unit | Merges wait until you are at a terminal |
| [2] Set aside, then land | The edits go to a saved ref the final message names | Inspecting and dropping that ref each time | Your in-progress edits vanish from the checkout until you restore them |

Tiebreaker for [1]: constraint S10 forbids a new recurring chore, and the unit makes the residual rare.

## Gotchas

- Failure-pattern grep: no matches found
- The keywords searched in `docs/failure-patterns.md`: main checkout, main worktree, fell through, worktree add, land cycle, dirty, tracked change, stash, classifier.
- The restore must require the index to equal HEAD at the restored paths (unstaged edits only); a staged edit is someone's deliberate act and should refuse.
- A stale `index.lock` from a killed fast-forward does not make `git status` fail or warn (the fact-check probed it); `land` refuses at its status check only because of the partly written files, and with the lock still there the fast-forward itself would fail after the merge commit is written. Removing the lock stays the owner's call.
- The classifier's behaviour is inferred from one refusal (`git checkout HEAD --`) and from `d6.sh` calls being allowed routinely; it was not tested here.

## Fact-check

A fact-check subagent ran the `code-fact-check` skill over this doc's claims about the scripts, the skill and git, at commit 1ef81488, including a second scratch-repository probe of the two fast-forward behaviours (both confirmed). Of 34 claims it found 22 accurate, 5 partly accurate, 4 inaccurate and 3 unverifiable, and none that changes the recommendation. Corrected after it: the line ranges of `land`, its `update-ref` call and `cmd_archive` (each off by a few lines); the record citation (the land refusal and the phone come from the brief); the list of checkouts the scripts run from (step 7's merge checkout added); the roadmap item's description; the claim that git refuses updating a checked-out branch (true of its porcelain, not `update-ref`); and the claim that a stale `index.lock` makes `git status` fail (it does not). Left unverifiable: what a killed fast-forward leaves (no kill was simulated), whether the 2026-12-02 edits were byte-exact archive output (the bytes were restored before anyone kept them), and the classifier's behaviour.
