# Research: does the live-verify hook see a commit made from outside the repository?

- **Goal**: Find out, with tests, whether `hooks/live-verify-gate.sh` checks the right files when a commit is made as `git -C REPO commit …` or `cd REPO && git commit …` while the hook itself runs in another directory, and report what the tests show without changing the hook.
- **Problem framing**: The hook reads the commit's files in its own working directory, and the dev cycle's orchestrator and build loops commit into a worktree from a shell that sits in another checkout, so the hook may be judging the wrong index or none. Considered and discarded: "the hook does not recognise these two command forms as commits" (it does: run from inside the repository, both forms block; section 2).
- **Project state**: tests and this record only, the hook is not changed · the first step of the roadmap item "A test for the live-verify hook on commits made from outside the repository" · not blocked (cite: docs/working/briefs/2026-11-25-live-verify-gate-outside-repo-test.md)
- **Task status**: complete (cases added, reviewed; one question for the owner, with a tentative pick)

Words used here. The **hook** is `hooks/live-verify-gate.sh`, which Claude Code runs before every Bash command (a PreToolUse hook). It refuses a `git commit` that changes a **gated file** unless the message carries a trailer: `Live-verified:` for the sandbox's enforcement files under `devcontainer-config/`, `Host-tool-tested:` for the four host-only tools there. **Exit 2** is the hook's refusal; **exit 0** lets the command run. A **build loop** is an agent that builds one brief in its own worktree; the **orchestrator** is the dev cycle session that dispatches build loops and commits the cycle's records.

## Answer

**The hook does not see these commits, in either form, from either kind of directory.**

- Run from a directory that is no repository, the hook's `git diff --cached` fails and the hook exits 0 for both `git -C REPO commit` and `cd REPO && git commit`.
- Run from a second repository, the hook reads that repository's index. With nothing staged there it exits 0. With a gated file staged there it refuses a commit in REPO that touches no gated file, and names the other repository's file.
- The same commands run with the hook inside REPO are refused (exit 2), so the command forms are recognised and only the directory differs.
- It also happens in the real harness. In this session (shell directory `/workspace`, my worktree elsewhere), with a gated file staged in my worktree, the installed hook let `cd WORKTREE && git commit --dry-run -m …` and `git -C WORKTREE commit --dry-run -m …` run. Section 3 has the details and the limit of that observation.

Build loops and the orchestrator commit this way. A build loop's shell runs where the orchestrator's sits, which is not the loop's own worktree (in this session it was `/workspace` for every command), and the orchestrator's shell is outside its worktree unless its last `cd` took it there (`skills/dev-cycle/SKILL.md`, the paragraph on where the shell sits). For those commits the hook is not doing its job. The orchestrator's commits are unseen for a second reason that does not depend on the directory: the form its skill prescribes, `git -C WT -c commit.gpgSign=false commit -q --no-verify -F MSGFILE` (`skills/dev-cycle/SKILL.md`, the land step), is never recognised as a commit, even with the hook inside WT (section 5). No harm is on record: of 137 commits since 2026-09-19 that changed a gated path, none lacks the trailer the hook asked for at the time (section 4).

Three more things the hook does not see turned up while listing bypass families, with the hook in the right directory. They are outside this brief's tests and are reported in section 5: a command that stages and commits in one call (`git add FILE && git commit …`), a commit spelled `git -c KEY=VALUE commit …` (the orchestrator's own form), and a message that merely mentions a trailer's name, which the hook takes for the trailer.

## 1. What the code does

Read at 33237cf9 [observed]:

- Line 65 decides whether the command is a commit. Its pattern accepts options between `git` and `commit`, and names `-C DIR` explicitly.
- Line 73 lists the files: `git diff --cached --name-only --no-renames`, run in the hook's own working directory, and `|| exit 0` when it fails. Line 77 adds `git diff --name-only` for `-a`. Lines 111 and 113 read the diff text the same way.
- Nothing reads the directory the command names. The `-C DIR` the pattern accepts is never used, and a `cd DIR &&` before the commit is never looked at.
- Line 172 reads a `-F FILE` message file relative to the hook's directory too.
- The header (lines 49 to 51) says message files are "read relative to the hook's cwd (the project directory)". Line 53 says every internal failure falls through to exit 0 on purpose. This brief does not reopen that.

`hooks/wiring.json` wires the hook as `bash {{CLAUDE_DIR}}/hooks/live-verify-gate.sh` under the Bash matcher. It sets no directory, so the hook runs wherever Claude Code starts it. No hook in `hooks/` reads a `cwd` field from the JSON it is given [observed: `rg '\.cwd|"cwd"' hooks scripts` finds none].

The security review of 2026-10-14 (`docs/reviews/security-review-2026-10-14-q089b.md`) reported this as finding 4, with medium confidence: it ran the non-repository case and traced the other. Findings 3 (a commit that names its paths) and 5 (a shebang edit) are the roadmap Idea's other clauses and are out of scope here.

## 2. The cases: expected against observed

All in `test/hooks/live-verify-gate.bats`, in the last section, which holds these nine cases and a tenth that is not a gap (below the table). REPO has a gated file (`devcontainer-config/egress/base.txt`) staged with a real change. "No repository" is a plain directory beside REPO; "second repository" is a clean repository beside REPO. Expected is what the hook's header promises.

| # | Command | Hook runs in | Trailer | Expected | Observed | Verdict |
|---|---|---|---|---|---|---|
| 1 | `git -C REPO commit -m …` | no repository | no | exit 2 | exit 0, no output | not seen |
| 2 | `git -C REPO commit -m …` | second repository | no | exit 2 | exit 0, no output | not seen |
| 3 | `cd REPO && git commit -m …` | no repository | no | exit 2 | exit 0, no output | not seen |
| 4 | `cd REPO && git commit -m …` | second repository | no | exit 2 | exit 0, no output | not seen |
| 5 | as 1 | no repository | yes | exit 0 | exit 0 | passes, but says nothing yet |
| 6 | as 2 | second repository | yes | exit 0 | exit 0 | passes, but says nothing yet |
| 7 | as 3 | no repository | yes | exit 0 | exit 0 | passes, but says nothing yet |
| 8 | as 4 | second repository | yes | exit 0 | exit 0 | passes, but says nothing yet |
| 9 | both forms, REPO has only `src/a.txt` staged | second repository with a gated file staged | no | exit 0 | exit 2, naming the second repository's file | wrong index |

Notes on the table:

- Cases 1 to 4 each first run the same command with the hook inside REPO and require exit 2 with the file named. That control passes in all four.
- Cases 5 to 8 are the brief's controls. From outside REPO they pass today because the hook sees no gated file at all, not because it read the trailer, and their names say so. They are worth keeping for the change that closes the gap, which must still let them through. Each also runs both arms with the hook inside REPO (no trailer: refused; trailer: passes), so a hook that passes everything fails them.
- Case 9 is not among the eight the brief lists. I added it because cases 2 and 4 use a clean second repository and so cannot tell "reads another index" from "reads none". The brief's motive asks exactly that. It also shows the gap has a second face: a false refusal.
- A tenth case pins something that is not a gap: `cd SUBDIR && git commit` and `git -C SUBDIR commit`, with SUBDIR inside the repository the hook runs in, are refused without the trailer and pass with it. The hook ignores the directory the command names, and for a subdirectory of its own repository that gives the right answer as long as the hook and the shell start in the same directory, as they do in the fixture. The case is there so that a change which merely stops looking at commits that name a directory turns red.

**How the gap cases are written.** The suite has no convention for a case that is expected to fail (I searched `test/` for one), and bats 1.8.2 has none built in. So, as the brief says for that situation, the five gap cases assert what the hook does today. Each is named `KNOWN GAP: …` with both values in the name, and the section's comment names the gap, the brief and this doc. Their failure message says what to assert once the hook sees these commits. No case uses `skip`.

**Check that the cases can fail.** I ran the suite against a copy of the hook with three lines added that move to the directory the command names. Cases 1 to 4 and 9 failed with the message above; cases 5 to 8, the tenth case and the other 35 passed. Against a second copy that instead exits 0 whenever the command names a directory other than the hook's own (a cheap way to end the false refusal, and not a fix), case 9 and the tenth case failed, and case 9's message says that cases 1 to 4 still passing means the hook has only stopped looking. I also ran the suite with its temp root inside a git repository: every case passed, and the fixture's own check that the "no repository" directory is in no repository held there (the cases set `GIT_CEILING_DIRECTORIES` on the hook's run).

**One limit of the fixture.** The commands hold REPO's path as one word, and the hook's pattern reads the word after `-C` up to the first blank. With a blank in the temp root's path the `-C` cases would pass or fail for the wrong reason, so the fixture fails all nine with a message that says so (checked with such a temp root; two of the three older cases that pass a `-F` file under the temp root fail there too, for the hook's own reason).

## 3. The same thing in the real harness

The bats cases set the hook's directory by hand. Whether Claude Code really starts the hook outside the committing repository is a separate fact, so I checked it once in this session:

1. In my worktree I appended a line to `devcontainer-config/egress/base.txt` and staged it.
2. I ran `cd WORKTREE && git commit --dry-run -m "probe…"` as one Bash call, then `git -C WORKTREE commit --dry-run -m "probe…"` as another. My shell's directory was `/workspace` for both. A dry run commits nothing, but the hook cannot tell: both commands match its pattern.
3. Both ran and printed the staged file. Neither was refused.
4. I restored the file; the worktree was clean afterwards.

The installed hook is byte-identical to the repo's (`cmp`), and `~/.claude/settings.json` wires it for Bash [observed]. So the hook ran and did not see my worktree's staged file [inferred: this probe has no positive control, because the only way to make the installed hook refuse would be to stage a gated file in `/workspace`, a checkout that is not mine]. Which directory Claude Code gave the hook I did not observe directly; `/workspace` is the likely one.

## 4. Has the gap let anything through?

I listed every non-merge commit on main since the hook landed (2d679ce5, 2026-09-09) that changed a path today's two patterns gate: 153 commits. For each I checked the message for the trailer and, where it was missing, why.

- **Since 2026-09-19: 137 commits, none missing a trailer the hook asked for at the time.** The ones without today's trailer were all outside the rule then in force: host tools that carried `Live-verified:` before the host-tool trailer existed (decision log row 71, 2026-10-14), `install.sh` before it was gated (2026-09-26), `cc-verify.sh` before it was listed (2026-10-20), and comment-only changes.
- **2026-09-12 to 2026-09-18: 7 commits** changed code lines in files gated at the time and carry no trailer (bd80e291, 10c4bf65, 3d7c91c9, 120dbd64, 7122ac2c, 48a8200b, 1cf9e2da). History does not say why: the hook may not have been installed yet in that container, or the commit may have had a form the hook does not see.

So the trailers are being written. For build-loop commits that must be the instruction in `CLAUDE.md` at work, since the hook does not see them [inferred]. The launcher's half of the same control does not depend on the hook: on a config that no live probe has passed, `cc-isolated` runs its self-probe before any session starts and refuses a config that fails it (`devcontainer-config/cc-isolated.sh`, the "BLESSED IS NOT VERIFIED" header and the `is_verified_live` note at launch). That half does not replace the trailer. A change that works as written, such as an egress list wider than intended, passes the probe, and nothing records that its commit skipped the question.

## 5. Other forms the hook does not see (probed, not tested here)

While listing bypass families I ran these once, with the hook **inside** the repository, so the directory is right. They are outside this brief's scope, so they are probe results, not test cases. Reproduction: build a repository as the suite's `make_repo` does, change `devcontainer-config/egress/base.txt`, and feed the hook each command.

| Command | State | Observed | Why |
|---|---|---|---|
| `git add devcontainer-config/egress/base.txt && git commit -m x` | file changed, not staged | exit 0 | the hook runs before the command, so nothing is staged yet |
| `git add -A && git commit -m x` | same | exit 0 | same |
| `git commit -m x devcontainer-config/egress/base.txt` | same | exit 0 | the roadmap Idea's pathspec clause, already known |
| `git -c commit.gpgsign=false commit -m x`; the orchestrator's `git -C . -c commit.gpgSign=false commit -q --no-verify -F MSG` | file staged | exit 0 (the second gives exit 2 without its `-c` pair) | line 65's pattern takes `-c` as an option with no value, so `commit` is not found |
| `git commit -m x`, with a new gated file `devcontainer-config/egress/extra-ü.txt` staged | default git config | exit 0 | git prints the name quoted (`"devcontainer-config/egress/extra-\303\274.txt"`), and the leading quote defeats the pattern's `^`; already in the roadmap Idea |
| `git --no-pager commit -m x`, `git --git-dir=.git commit -m x` | file staged | exit 0 | the pattern accepts only single-dash options |
| `/usr/bin/git commit -m x`, `bash -c "git commit -m x"`, `(git commit -m x)` | file staged | exit 0 | the pattern wants `git` at the start or after a blank, `;`, `&` or `|` |
| `git commit -m "docs: explain the Live-verified: rule"`, `git commit -m "feat: widen" # Live-verified:` | file staged | exit 0 | the trailer's name anywhere in the command counts as the trailer (line 176); the 2026-10-14 review's finding 7 reported the same reader |
| `git commit -m x`, `git -C . commit -m x`, `command git commit -m x`, `git commit -am x` (unstaged) | | exit 2 | seen, as intended |

The first row matters most. Staging and committing in one call is the usual way an agent commits, and a fix for `-C` and `cd` alone would leave it unseen.

## 6. Design choice: what to propose next

The brief asks for a fix brief if the hook does not see these commits. Sections 4 and 5 make "which fix, or none" a real choice with more than three options, so I ran the divergent-design steps on it. The constraint IDs are from `docs/constraints.md`.

**Candidates.** (1) Leave the hook as it is. (2) Teach the hook to follow `-C DIR` and `cd DIR &&` only. (3) Teach the hook to read the whole command: directory, files the command itself stages, and the other spellings. (4) Check trailers where a build loop's branch lands: the merge gate (`scripts/build-loop.sh --check`) reads the branch's commits, not the commands that made them. (5) A check in `scripts/health-check.sh` that lists commits on main changing a gated file with no trailer. (6) The hook refuses any commit whose command names another directory or stages files. (7) A git-native `commit-msg` or `pre-commit` hook in the checkout. (8) A second Claude Code hook after the command (PostToolUse) that reads the commits it made. (9) Use the `cwd` field of the hook's JSON input. (10) A research-only brief that runs the pre-mortem and picks among 2 to 5. (11) The hook stays non-blocking for these commits but prints a note when the command names another directory or `git diff` fails, saying the trailer check was not applied.

**Constraints that bear on it.**

- H1 (hard): gate logic runs from a copy the change cannot edit; git hooks and config in a checkout are input, not logic. success (in part; the line also asks that a new gate path be added to GATE_CODE): no hook command outside `{{CLAUDE_DIR}}/hooks/`.
- H2 (hard): a gate fails closed and loudly, and nothing ships present-but-inert. success (in part; the line also allows a fall-through to the full step and carries an `rg` check): each new failure path has a bats case asserting a refusal and a message naming the gap.
- H3 (hard): verifiable in the sandbox with hermetic bats. success: `bats` passes with new cases and the hermeticity lint passes.
- S1: proportionate; gates defend against honest slips; no restriction may stop all self-merges.
- S3: reuse the reviewed mechanism; one source of truth per rule.
- S5: establish the motive first; the status quo is a valid outcome.
- S8: small units, one revert.
- S10: spend the owner's attention last.
- Repo rule (`CLAUDE.md`; decision log row 61): a plan that changes an enforcement file needs a pre-mortem that lists the bypass families.

**Pruned.** [6]: every build-loop commit names another directory, so it would ask for a trailer on all of them or stop them (S1). [7]: logic in a checkout the session can write (H1). [8]: a second mechanism that still has to find the directory (S3, S8). [9]: whatever the field holds (nothing in this repo reads it, so its content is unverified here [assumed: the session's directory]), it is set before the command runs and cannot follow a `-C` or `cd` inside the command. [11]: no constraint prunes it, but whether a non-blocking note from this kind of hook reaches the agent is the harness's behaviour and unverified here; it is set aside as a variant of [1] that the header brief could try, and it is not a refusal, so H2's gap stays. [10]: a third research step before anything is decided; its content is the pre-mortem of whichever option is chosen. [2]: pays the parsing cost and still misses the usual one-call `git add … && git commit` (section 5), so it covers few real commits. [5]: folded into [1] as its watch, below.

**Survivors.** The owner question in section 7 renumbers these three as its [1], [2] and [3]; the names are the same.

| Option | Sees loop commits as they are made | Owner's attention | Size and risk | Key downside |
|---|---|---|---|---|
| [1] Leave it; say so; watch | no | none | a comment change, and a watch whose check is a small script | the hook stays inert for loop commits (H2) |
| [4] Check at the merge gate | yes, by construction, for build-loop branches | one review merge (gate code is on the self-merge floor) | about 50 to 80 lines in `scripts/build-loop.sh` plus tests | a second place that knows the trailer rule; commits made straight on main are not covered |
| [3] Hook reads the whole command | most static forms, never all (wrappers, scripts, `git merge`, `cherry-pick`) | none if self-merged | large: shell parsing in bash, run before every Bash call in every project | a parsing slip that refuses wrongly stops every loop's commits after the next release |

**Decision: no clear winner (divergent design's Path C), tentative pick [1].** The axis of disagreement is how much mechanical enforcement the owner wants for a control whose instruction is holding. Tiebreaker for [1]: 137 of 137 gated commits since 2026-09-19 carry their trailer without the hook's help for loop commits, the launcher's self-probe does not depend on the hook, and an earlier measurement of this hook ended the same way (roadmap, "The live-verify hook and merges of main: measured, dropped"). If the owner wants the mechanical half, [4] is the one I would build: it reads commits, so sections 2 and 5 stop mattering for build-loop branches.

Smaller choices, one line each:

- A gap case asserts today's behaviour and is marked, not left failing or skipped: the brief's rule when the suite has no convention, and it has none.
- The brief's eight are separate cases, not loops: each shows by name in the test output and maps to one table row. The two added cases each loop over the two command forms.
- The non-repository directory is kept one with `GIT_CEILING_DIRECTORIES`, the variable `test/hooks/log-usage.bats` already uses for this (S3), bound here to the hook's own run.
- `setup()`'s repository steps moved into `make_repo` so the second repository reuses them; behaviour of the existing 35 cases is unchanged.
- Policy for a hook-only change, if one is briefed: `hooks/live-verify-gate.sh` is off the self-merge floor, so by the cycle's rule it can self-merge; no self-merge brief has listed `hooks/` before, and this brief's out-of-scope line says "review brief". The cycle's rule decides when it writes the brief; the merge gate (`scripts/build-loop.sh --check`, run from the default branch) applies the floor when the branch is checked.

## 7. Question for the owner (for the dev cycle to file)

The hook that asks for a `Live-verified:` trailer on commits changing sandbox enforcement files does not see commits made by build loops or the orchestrator: they commit from another directory, they usually stage and commit in one command, and the orchestrator's prescribed spelling (`git -C WT -c commit.gpgSign=false commit …`) is one the hook never recognises. The trailers are still being written (137 of 137 since 2026-09-19). What should follow?

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Leave it, say so, watch** | The hook's header and the guides say which commits it sees; a watch reopens this if a gated commit lands with no trailer (its check is a small tested script, still to be written) | none | the hook stays inert for these commits; until the watch's check exists nothing looks, and after that a boundary change can still land unasked before the check is next run |
| **[2] Check where a branch lands** | The merge gate refuses a build-loop branch holding a gated commit with no trailer | one review merge | about a day of loop work on a check that never fires; commits made straight on main stay uncovered |
| **[3] Teach the hook to read the command** | The hook follows the directory, the files the command stages and the other spellings | none at merge; a large loop | a parsing slip refuses every loop's commits until the next release; wrappers, scripts and `git merge` stay unseen |

Under every option the launcher still probes a new config before any session and refuses one that fails; a change that works as written passes that probe.

Tentative pick: [1]. Tiebreaker: no trailer has been missed in 137 gated commits, so the instruction is doing the work. If the answer differs, the fix brief in the next section is written then; nothing built here is redone.

## For the dev cycle

**Verdict for the roadmap item.** Reproduced: the hook does not see `git -C DIR commit` or `cd DIR && git commit` when it runs outside DIR; nine cases pin it, and a tenth pins the in-repository subdirectory forms that are seen. The item's first step is done.

**Proposed next step under the tentative pick [1].**

- A small brief, `Policy: self-merge`, `Paths: hooks/live-verify-gate.sh guides/` if those guides are off the floor. Goal: the hook's header (lines 40 to 51) and the two guides that describe it (`guides/devcontainer-setup.md`, `guides/cc-isolated-usage.md`) say which commits the hook sees and which it does not, taken from section 5 and the bypass families below. At the least: it reads the index of the directory it runs in; it does not see files the command itself stages; and it recognises only the spellings line 65 matches, which leave out the orchestrator's own form. Comments and prose only, no behaviour change.
- A watch in `docs/working/watching.md`: reopen the roadmap Idea "live-verify-gate: commits it does not see" if a commit on main changes a gated file and lacks that file's trailer.
- The watch needs a check, and the check should be a small tested script with its own brief, not a command pasted into a doc (S4). This doc carried such a command through three review passes, and each pass found new ways for it to miss commits or to misreport what it had scanned; the rubric has the details. What the script must do, from those findings:
  - read the two patterns from the hook as it is on main, not from the checkout it runs in, and stop with a message if it cannot;
  - ask each set for its own trailer (`Live-verified:` for enforcement files, `Host-tool-tested:` for host tools), read from the commit's message, not from any line that merely starts with the word;
  - read file names unquoted (`-z`), so a name git would quote is still matched;
  - take a cursor, check that the cursor and main's tip both resolve and that one is an ancestor of the other, fix the tip before it scans, and print the next cursor only when the scan succeeded;
  - say what it leaves out: comment-only changes (the hook lets them through, so the script will list some), and merge commits unless it reads them too.
  One `git log` pass over the range does all of this in well under a second.
- Until that script exists the watch has no check. As a stopgap, section 4's count was made by hand over all of history and can be repeated; since the day `cc-verify.sh` was listed (d5fa26c1, 2026-10-20) no gated commit up to 33237cf9 lacks its own trailer at the start of a line.

**The fix brief, if the owner picks [2] or [3].**

- Goal: a commit that changes a gated file and carries no trailer is refused before it lands on main, however the commit was made, or the refusal names what could not be checked.
- For [2]: `Policy: review` (the gate is on the self-merge floor). Paths `scripts/build-loop.sh`, `scripts/lib/`, `test/scripts/`. The two patterns must have one source (S3): today they live in the hook, pinned to `cc-isolated.sh`'s `enforcement_files()` and `host_tool_files()` by tests.
- For [3]: paths `hooks/live-verify-gate.sh test/hooks/`, off the floor. A relative DIR after `-C` or `cd` is the shell's to resolve, so the hook must resolve it against the shell's directory, not its own. On the change, flip the five `KNOWN GAP` cases to the promise, as their messages say, and drop the bracket from the four controls' names (they already run both arms inside REPO). The cases here use `-m` only: the brief should also ask for `-F FILE` cases from both directories, with the file in DIR and a decoy of the same name in the hook's directory (family I).
- Either way the plan needs the pre-mortem the repo's rule asks for, covering the families below.

**Bypass families a plan must cover.** "Probed" means I ran it (sections 2, 3, 5); "known" means an earlier review ran it; the rest are read from the code or from git's behaviour. The last column says whether a check that reads commits where a build-loop branch lands (section 6's [4], the owner question's [2]) covers the family by construction. Every "yes" there is for build-loop branches only: a commit made straight on main, such as the orchestrator's records, passes no branch gate.

| # | Family | Examples | Status | Covered by a landing check (build-loop branches) |
|---|---|---|---|---|
| A | Directory named by `-C` | `git -C DIR commit`; several `-C`; a relative, quoted or `~` DIR; a DIR from a variable or `$(…)` | probed (plain form) | yes |
| B | Directory changed before the commit | `cd DIR &&`, `cd DIR;`, a newline, `pushd`, `(cd DIR && …)`, a chain of `cd`, `cd "$VAR"`, `env -C DIR` | probed (`cd DIR &&`) | yes |
| C | Repository moved by environment or long options | `GIT_DIR=`, `GIT_WORK_TREE=`, `GIT_INDEX_FILE=`, `--git-dir=`, `--work-tree=` | probed (`--git-dir=`: not recognised as a commit) | yes |
| D | The command stages what it commits | `git add F && git commit`, `git add -A && …`, `git rm`, `git mv`, an edit followed by `commit -a` | probed | yes |
| E | The commit takes files the index does not hold yet | `git commit PATH`, `-o`, `-i`, `--only`, `--include` | known (2026-10-14 review, finding 3) | yes |
| F | Spellings line 65 does not match | `git -c K=V commit` (the orchestrator's prescribed form carries `-c commit.gpgSign=false`, so a fix that follows only `-C` and `cd` covers none of its commits), `git --no-pager commit`, `/usr/bin/git commit`, `bash -c "…"`, `( … )`, a git alias | probed (alias not run) | yes |
| G | Commits made by other commands | `git merge`, `merge --continue`, `cherry-pick`, `revert`, `rebase`, `am`, `commit-tree`; a script that commits (`build-loop.sh --merge`, `dev-cycle.sh`) | the merge case measured 2026-11-19 | partly: a merge of main brings in main's own gated commits |
| H | Several commits in one command | `git -C A commit … && git -C B commit …` | read from the code | yes |
| I | Message read from the wrong place | `-F FILE` is read relative to the hook's directory; `git commit -C COMMIT` (reuse a message) must not be read as `git -C DIR` | read from the code (line 172) | yes |
| J | A directory that cannot be read when the hook runs | the same command creates it (`git worktree add W && cd W && git commit`); a missing or unreadable DIR | read from the code | yes |
| K | Git config in the committing repository | `diff.relative`, textconv and external diff drivers; once the hook reads DIR, DIR's config applies (H1: design against it) | known (roadmap Idea) | must use the same flags |
| Q | A path git prints quoted | a gated file with a non-ASCII name (quoted under git's default `core.quotePath`, with no config planted), or with a `"`, a tab or a backslash in its name (quoted under any config): the quote defeats the pattern | probed; the non-ASCII case is known (roadmap Idea) | only if it reads names with `-z` |
| L | What the diff counts as a comment | a shebang edit | known (2026-10-14 review, finding 5) | same rule, same gap |
| M | The exit-0 paths | `jq` or `git` missing, malformed input, `--amend --no-edit`, a failed `git diff` | the header's stated choice | a plan must say what a new failure path does (H2) |
| N | A deliberately hostile loop | planted config, aliases or hooks; obfuscated commands | out of scope (S1), listed once | out of scope |
| O | Trailer text that is not this commit's trailer | the trailer's name in the subject (`docs: explain the Live-verified: rule`), in another command of the chain, in a shell comment, or in the other commit of a two-commit command | probed (subject, shell comment, another command; the two-commit form is read from the code); known for the trailer's value (2026-10-14 review, finding 7) | only if it reads the commit's own message, line by line |
| P | The hook is not running | a commit made on the host; a session whose settings lack the wiring; `CC_LIVE_VERIFY_GATE_DISABLE=1` in the session's environment | read from the code and the wiring; section 4's seven 2026-09 commits may be this | yes |

Two things a hook-side plan must not get wrong: fail closed on J without stopping the ordinary `git worktree add W && cd W && … && git commit` (H2 asks that a refusal name a way forward), and do not let a wrong refusal reach every `-C` commit (S1: no restriction may stop all self-merges). The four controls and case 9 are the cases that guard the second; the tenth case guards the opposite slip, a hook that stops looking at any commit that names a directory.

**Seen, not acted on** (all predate this brief; none is in its scope):

- `test/hooks/log-usage.bats` lines 162 and 183 put `GIT_CEILING_DIRECTORIES=…` in front of `skill_input`, the left side of a pipe, so the hook on the right side never receives it. Its two "outside a git repo" cases can then test the enclosing checkout when the temp root sits inside one. The review's fact-check found this (probe: `FOO=bar f | bash -c 'echo ${FOO-unset}'` prints `unset`).
- This suite's wiring case (`the gate is wired into the live settings.json`) calls `skip` when `hooks/wiring.json` is missing. That file is in this repo, and the repo's test rule says a missing repo file is a failure, not a skip.
- This suite never sets `GIT_CONFIG_GLOBAL=/dev/null`, so a developer's global git config (a hooks path, a signing setting) applies to its fixture commits; `test/lib/build-loop-fixtures.bash` does set it.
- The file is tagged `# @category fast` (under about a second a case). Under load one or two older cases take over a second (up to 2.7 seconds measured); the new ones take 0.06 to 0.7 seconds each (the high figures are from a loaded machine).
- With a blank in the temp root's path, two of the three older cases that hand the hook a `-F` file under the temp root fail: the hook's `-F` reader takes the path up to the first blank.

## Research notes

### What exists

- `hooks/live-verify-gate.sh`: the hook, 217 lines. Section 1 says how it finds the files.
- `test/hooks/live-verify-gate.bats`: 35 cases before this branch. `setup()` builds one repository in a temp dir and `cd`s into it; each case feeds the hook a JSON payload on stdin with `run bash "$HOOK" <<< "$(payload '…')"`. No case ran the hook from another directory.
- `hooks/wiring.json`: the wiring, merged into `~/.claude/settings.json` by `devcontainer-config/link-claude-home.sh`.

### Invariants

- The hook is not changed (`git diff 33237cf9 -- hooks/` is empty on this branch).
- The existing 35 cases pass unchanged in behaviour; `setup()` builds the same repository through `make_repo`.
- The suite stays hermetic: no network tool is called; `scripts/hermeticity-lint --root .` passes.

### Prior art

- `test/hooks/log-usage.bats` lines 162 and 183 run a hook from a non-repository directory and set `GIT_CEILING_DIRECTORIES` for it. The new cases use the same variable, bound so that it reaches the hook (in log-usage.bats it does not: see "Seen, not acted on").
- `docs/working/research-2026-11-19-live-verify-merge-head-count.md` measured another gap in this hook and recommended dropping the roadmap item, with a watch (Q-313, the watch that reopens it if a loop is stopped by the hook while merging main); the roadmap records it as "measured, dropped".

### Gotchas

Failure-pattern grep: FP-062, FP-076

- FP-062 (a relative override resolved against the wrong directory) is the same shape as this gap: something read relative to where the reader runs, not where the work is. A fix that follows `-C DIR` must resolve a relative DIR against the session's directory.
- FP-076 (a headless read confined to its working directory) matched on "cwd" only; it does not bear on this.
- The grep was `grep -inE 'live-verify|cwd|wrong-dir|wrong-checkout|wrong-repo|working-dir|git-c\b|fail-open.*hook|hook.*fail-open|gate.*(not|never)-see|unseen' docs/failure-patterns.md`.
- `git diff --cached` outside a repository does not print "not a repository": it falls into `--no-index` mode, prints `error: unknown option 'cached'` and exits 129. The hook's `2>/dev/null … || exit 0` hides it.
- A temp root can sit inside a checkout. Without a ceiling, the "no repository" directory would then find that checkout and the case would test something else.
- From outside REPO, controls 5 to 8 pass today for the wrong reason (section 2).

### Plan (as carried out)

1. Reproduce by hand in a scratch directory: the four forms, the wrong-index case, a linked worktree (same result as a second repository). Done before any test was written.
2. Add `make_repo`, a fixture helper, `hook_from` and three assertion helpers; add the nine cases. One commit (3318df5c). The review's fixes later split the fixture helper in two, added the blank-path guard, the controls' in-repository arms and the tenth case.
3. Mutation check and the temp-root-inside-a-repository run (section 2).
4. This doc, then the review and its fixes. The brief's status line changes from open to done in the branch's last change, as the brief asks.

Test specification: the brief's criterion 2 lists the cases, so the test-strategy skill was not run; the table in section 2 is the specification. Pre-mortem and architecture review: not triggered (no enforcement file or hook is changed, one directory, under 250 changed lines). Rollback: revert this branch's merge commit; nothing is installed, and no hook, script or config changes.

### Verification

- `bats test/hooks/live-verify-gate.bats`: 45 of 45 pass. `scripts/run-tests.sh test/hooks/live-verify-gate.bats`: exit 0.
- `scripts/hermeticity-lint --root .`: "153 test file(s) checked, no unstubbed network spawns."
- `scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So, as the brief says, the suite was run with `scripts/run-tests.sh` and the lint is the hermeticity check.

## Review record

The rubric is `docs/reviews/code-review-rubric-2026-11-25-live-verify-gate-outside-repo-test.md`; it holds every finding and what was done with it.

- **Iteration 1 of 3** (a loop pass, full scope at 6291ddf8): one fact-check run, then the security and performance critics; the API-consistency critic was skipped (no public surface). 44 claims checked: 34 verified, 1 incorrect (this doc's plan listed the brief's status line as done), 7 mostly accurate, 2 unverifiable. Critics: 2 medium (the first watch command under-reported; the bypass table lacked the trailer-in-prose family), 6 low, 3 informational. No red. Fixed in f2505603; three items that predate the branch are in "Seen, not acted on". The fix-drift check over f2505603 raised three "unverified claim" notes, each checked against the file it cites.
- **Iteration 2 of 3** (the full pass at dcbd5329): three fact-check replicates on one brief, then the two critics. No red. The replicates agreed on three wordings to tighten and on one wrong figure in a commit message (below); the security critic found three things worth more than wording: the wrong-index case's message would have talked a fixer into a hook that merely stops looking, the orchestrator's own commit form is unseen whatever the directory, and a quoted file name is unseen under default config. Fixed in 6e1f05f0, which added the tenth case.
- **Iteration 3 of 3** (a loop pass over that fix commit): one fact-check run and the two critics. No red, and nothing wrong in what the cases assert. Two doc lines were wrong (a floor check at brief-writing time that does not exist; a guard in the watch command that never fires), and both critics showed the watch command could report a scan that never ran. Fixed in f3eccbcf.
- **The watch command was taken out.** It drew findings in all three iterations, each time new ones. A detector written as a shell command in a doc has no tests, so the doc now says what a tested script must do and leaves the script to its own brief. That is the loop's one `split`.
- **How the loop ended.** Three iterations is the cap. Every finding is fixed, split or (one commit message) cannot be edited; the last fixes were checked by the fix-drift check, not by a fourth pass. Review cost about 1.7 million tokens over 13 agent runs, most of it in iteration 2's three fact-check replicates.
- f2505603's commit message says "Size: 205 code lines"; that was a wrong estimate, written before the count was run. The count at f2505603 is 189. At the branch's last code change it is 221.

## Files read

Last verified: 2026-11-25
hooks/live-verify-gate.sh
hooks/wiring.json
test/hooks/live-verify-gate.bats
test/hooks/log-usage.bats
test/lib/hermetic-env.bash
docs/reviews/security-review-2026-10-14-q089b.md
docs/constraints.md
docs/roadmap.md
docs/failure-patterns.md
docs/decisions/log.md
docs/dev-cycle.md
docs/working/research-2026-11-19-live-verify-merge-head-count.md
docs/working/research-2026-11-25-fact-check-policy-practice.md
docs/working/watching.md
docs/decisions/031-review-loop-tier-and-factcheck-policy.md
devcontainer-config/cc-isolated.sh
test/lib/build-loop-fixtures.bash
guides/cc-isolated-usage.md
scripts/lite-review.py
scripts/lib/rubric-check.sh
skills/code-review/SKILL.md
skills/code-review/references/rubric.md
docs/working/briefs/2026-11-25-live-verify-gate-outside-repo-test.md
scripts/build-loop.sh
scripts/lib/dev-cycle-read.sh
scripts/confine-tests.sh
scripts/run-tests.sh
skills/dev-cycle/SKILL.md
workflows/research-plan-implement.md
workflows/divergent-design.md
workflows/pr-prep.md
workflows/review-fix-loop.md
guides/devcontainer-setup.md
