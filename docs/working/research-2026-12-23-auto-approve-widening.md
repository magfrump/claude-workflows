# Research: what stops to ask, which approval hooks do nothing, and what to widen

- **Goal**: Say which auto-approvals and hooks do nothing and can go, and give the owner the pros and cons of changing which are active, so that fewer safe commands stop to ask.
- **Problem framing**: Commands stop to ask; find what asks, then what would stop it. Considered and discarded: "the auto-approve hook approves too little" (it plays no part in any stop on record here).
- **Project state**: this branch delivers research only, no hook or setting changes · replaces the body of Q-475 (the open owner question on the auto-approve hook) · not blocked (cite: docs/working/briefs/2026-12-23-auto-approve-widening.md)
- **Task status**: complete

## Summary

1. **Every permission stop on record here came from the write guard** (`hooks/guard-trusted-writes.py`), none from a missing approval. In 30 days, 67 calls stopped to ask. All 67 replay as the guard's "ask", in the 4 sessions where it fired, each after a web fetch.
2. **None of the 67 aimed at a file the guard protects.** 37 were scratch files written with the Write tool. 30 were shell commands that wrote scratch files, a commit message or a tracked file under `docs/`, or wrote nothing, and named a skill or instruction file.
3. **The auto-approve hook is inert in this container.** It approved 8 of 65,154 shell commands, and Claude Code runs all 8 without it. The sessions run in Claude Code's `auto` mode, where a classifier, not the owner, decides what no rule covers.
4. **Allow rules, the auto-approve hook and permission modes cannot lift a guard ask.** With all of them in place, `bypassPermissions` included, a call still prompts when another hook says "ask" (measured on 2.1.357). One other thing can: a hook on the later `PermissionRequest` event, which answers the prompt itself. It is a worse way to do what a change to the guard does (section 3).
5. **Outside `auto` mode the hook would not help much either.** Of 400 real commands replayed in the default mode, 323 prompt. The hook with this project's rules saves 0, with the shelved 778-rule list 11, with 8 rules 10.
6. **Recommended, as two separate decisions:** let the guard pass scratch files (widens; with the fix already in progress it covers all 67), and retire the auto-approve hook.

## Method, and what it misses

**Period and records.** This container's transcripts for the project: 55 sessions, 2026-11-24 to 2026-12-23 21:08 UTC, Claude Code 2.1.331 to 2.1.356. They hold 65,154 Bash, 2,986 Write and 1,398 Edit calls; 59,631 of the Bash calls are subagents'. [observed]

**How a stop is recognised.** Each tool result carries a `permissionDecision` record. A call a person answered has `source: user_temporary`; one the person declined has `toolDenialKind: user-rejected` and no decision. This settles what the earlier feedback could not see (an approved prompt was thought to leave no trace). Two checks agree with it: [observed]
- Replaying the calls made after a session's first web fetch, and every stop, through the installed guard gives "ask" for exactly 67 calls. 54 are recorded as approved by a person and 13 as declined. No call the guard asks about ran without a person's answer.
- The transcripts' separate hook records show 31 Write and 23 Bash approvals from the guard, the same 54.

**What it misses.**
- "Declined" also covers a call that was held when its agent was stopped, so the 13 may hold no real "no".
- 11 more calls are marked declined or cancelled that the guard does not ask about, and one that it refuses. They were commands running when stopped, or calls skipped with a held sibling. They are not counted.
- A wait includes the time the command ran.
- Other repositories' transcripts are not here; their feedback files are used below.
- Transcripts older than 30 days are gone.

**Default-mode replay.** The re-test's harness (`docs/working/research-2026-12-15-permission-premises-retest.md`, Appendix A): the real `claude` 2.1.357, a fake API, a stub shell, a fresh temp `HOME` and `CLAUDE_CONFIG_DIR`. Nothing under test ran, and no quota was used. Inputs: 400 commands drawn at random (fixed seed) from the 54,037 distinct ones that ran unasked, and 200 more from the main thread's 5,020, leaving out any that name a credential. Project, home and scratch paths were rewritten to a stand-in tree. The rules sat in the user settings, so workspace trust plays no part. Each session issued 40 commands. A file missing from the stand-in could change a verdict; none of the prompt reasons names one.

The replay scripts were scratch and are not kept. "Repeating the count" below holds the part worth keeping.

## 1. What really stopped to ask

| Kind | Count | Approved | Declined or stopped | Example, redacted |
|---|---|---|---|---|
| Write tool, scratch script in the job folder under the config dir | 31 | 31 | 0 | Write `~/.claude/jobs/ID/tmp/REVIEW/setup.sh` |
| Write tool, test fixture with a policy-like name in the session scratchpad | 6 | 0 | 6 | Write `SCRATCH/fixture/.claude/settings.json` |
| Shell command that writes something, or looks to the guard as if it does, and only mentions a skill or instruction file | 23 | 18 | 5 | `cat > $S/brief.md <<'E'` … "read `…/skills/NAME/SKILL.md`" … `E` |
| Shell command that builds a fixture or a copy with a policy-like name in scratch | 7 | 5 | 2 | `mkdir -p a/test/skills/s/fixtures; : > a/test/skills/s/…` |
| **All** | **67** | **54** | **13** | |

- **Who:** 65 of 67 were subagents' calls, where a prompt is easy to miss.
- **How long:** the 23 approved shell commands waited a median of 9 minutes, 10 of them over 10 minutes, the longest 87. The 31 approved writes waited a median of 34 seconds, the longest 13 minutes. The 13 others were held 10 to 129 minutes.
- **Where:** 2026-12-04 (8), 2026-12-09 (32), 2026-12-23 (27, in two sessions).
- **What did not stop to ask:** 389 shell commands the guard refused outright, 74 deletions Claude Code's own safety check refused, 6 calls the auto-mode classifier refused or could not judge, and 5 refused by a deny rule. The agent gets a message and goes on.

**Other repositories** (`docs/working/feedback/`):

| Repository | Stops reported | Cause |
|---|---|---|
| belegarth-herald, 2026-10-17 to 2026-11-12, every session in `auto` mode | 9 writes after a web search (F-007); 3 shell commands, each declined or interrupted (F-003, F-011) | The guard, for the 9. Not known for the 3 |
| philosophy-research | "Basically every worktree" asked on each write; about 937 writes were eligible (F-019 to F-021) | The guard: one fetch marked every agent, and worktrees sat under `.claude/`. Both parts of the path cause are since fixed (the guard's header, "Worktrees") |
| behemoth-arsenal | None | |

So the guard is also the largest known cause elsewhere. The three belegarth shell commands are the only reported stops that an approval might have prevented. One of them needed a command copied out of a skill file, which no longer exists.

## 2. What is inert

### The auto-approve hook, in use

It approved 8 of 65,154 commands: six `git -C /workspace branch -d …` and two `git -C /workspace show …`. Replayed with no hook and the same rules, all 8 run. The installed hook is the one from before the narrowing (the image holds 05245c92b), so 54f4eb4c is not why. [observed]

### The auto-approve hook, by shape

The 168-call corpus gives the same verdicts on 2.1.357 as on 2.1.354, call for call. Of the 45 calls approved before the narrowing, 30 are native, 13 are not, and 2 belong to a rule set that removes the Bash tool. The narrowing took 5 of the 13.

| Approval shape | Native already? | In the 600 real commands |
|---|---|---|
| Single commands and pipes of allowed parts, `&&` and `;` lists of allowed parts, quoted words, output to `/dev/null` | **Yes: inert** | Nothing gained |
| An allowed read-only command after `cd` to another folder (`cd /tmp; ls`, `cd DIR && git log`) | No, Claude Code asks | 10 of 400, only once `cd` and `git` rules exist |
| `ls -la` and `ls /tmp` on two lines | No | None |
| Expansions Claude Code cannot check (`${HOME}`, `$1`), `$'…'` quoting (2 calls), closed descriptors (`1>&-`, 2 calls), a heredoc holding a plain variable | No | None |
| Path under a prefix rule, 5 calls (removed by 54f4eb4c) | No | None: the old and new hooks gave the same answer on all 400 |

The hook was added on 2026-07-09 because Claude Code could not match piped and compound commands. It now can.

### The other wired hooks

None is inert.

| Hook | What it does that Claude Code does not | Seen in these records |
|---|---|---|
| `guard-trusted-writes.py` | Refuses shell writes that name global policy files; asks before writes to skills, memories and instruction files once the session has fetched a web page | 389 refusals, 67 asks |
| `web-taint-mark.py` | Records the fetch the guard's ask depends on, and shows it | 94 notices. Useless without the guard's ask |
| `live-verify-gate.sh` | Refuses a commit of a container-boundary file with no statement of how it was checked | No refusal seen. A gate that never fires still does its job |
| `claude-config-audit.sh` | After an edit to a policy file, reports hidden characters and text that switches safety off | No finding seen |
| `log-usage.sh`, `log-usage-post.sh` | Write the usage log | A 2.3 MB log, current |
| `batch-feedback-routing-reminder.sh`, `dd-routing-reminder.sh` | Remind the model to split a batch, or to compare options | 260 and 15 reminders |

### Candidates to remove

| Candidate | Evidence | What removing it changes |
|---|---|---|
| `auto-approve-allowed-commands.sh`, its test file and wiring entry (1,073 and 759 lines) | 0 commands in 30 days that needed it; 0 of 600 replayed with this project's rules | Nothing here. A session outside `auto` mode, in a project with broad rules, would be asked about `cd DIR && git …` again. No call can start running because the hook is gone. A hook process per shell command goes: 0.16 s as installed, 0.23 s as on main (`docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md`). It is the slowest of the three hooks that run together; without it the wait for all three fell by 40 to 75 percent, 0.04 to 0.2 s, in timings on a loaded machine |
| The guard's ask on scratch files | 37 asks, none on a protected file | Section 3, option G2 |

## 3. What to widen

### Two facts that decide most of it

Measured on 2.1.357 with three harmless commands: [observed]

| Setup | Result |
|---|---|
| One hook says "ask", another says "allow", and allow rules match | Prompts, 3 of 3 |
| A hook says "ask", in modes `default`, `acceptEdits`, `dontAsk`, `auto`, `bypassPermissions` | Prompts, 3 of 3 in each |
| A hook says "ask", and a `PermissionRequest` hook says "allow", in `default`, `auto`, `bypassPermissions` | Runs, 3 of 3 in each. Main thread only; a subagent's prompt was not tried |

And in `auto` mode a hook's "allow" is recorded in place of the classifier's verdict. So there, widening the hook or the rules removes no prompt; it removes a review. [observed in the 8 records; that the classifier was not consulted is inferred]

### The ways to widen, compared

"Default mode" is how many of the 400 commands prompt; 323 is the baseline with this project's 20 rules. The main-thread sample gives 177 of 200 for every row marked †.

| Way | Of the 67 real stops | Default mode, of 400 | What it could let through without a sandbox | What lets that through today |
|---|---|---|---|---|
| Leave it † | 0 | 323 | Nothing new | |
| Restore what 54f4eb4c removed † | 0 | 323 | Rules of a folder you have not trusted; a write whose target is hidden in a variable, onto a file an `Edit` rule denies | The installed image still has it |
| 778-rule list, no hook † | 0 | 322 | `git log --output=FILE` onto the settings file, `man -l`, `date -f` | In `auto` mode, whatever the classifier passes |
| 778-rule list with the hook † | 0 | 312 | The same, and `git diff --no-index` with a glob that reads the login file | Same |
| 8 rules (`cd`, `ls`, `wc`, `git diff`, `log`, `show`, `status`, `rev-parse`) with the hook | 0 | 313 | `git log --output=FILE` and the `git diff --no-index` read; git settings of any folder it enters | Same |
| More shapes in the hook: the version from before the shape check, with the 778 rules | 0 | 311 (main thread: 174 of 200) | Everything decision-log row 64 closed, such as a command hidden in `$(( ))` | Same |
| One rule, `Bash`: allow every shell command | 0 | 0 | Everything on the leak list | Same |
| `auto` mode | In use: the 67 happened under it | Not replayed: it needs a live model | What the classifier misses | It is what runs today |
| `bypassPermissions` mode | 0 | None expected; `touch` with no rule ran | Everything on the leak list | |
| A `PermissionRequest` hook that says "allow" | Up to 67; not tried for subagents, who made 65 | Not replayed | It sees the prompt, not why it was raised. A broad one also answers Claude Code's own safety prompts; a narrow one needs a second copy of the guard's path rules | Nothing |
| **Change the guard** (below) | **37 to 67** | Not applicable | See below | |

Why rules help so little: the prompts are about form. Of the 323, 273 hold a line that changes or sets a folder, 187 use a variable, about 100 run an interpreter, and 4 are single simple commands. Claude Code's stated reason is that part of the command cannot be checked before it runs for 134, and a folder change before a git command for 69; for 98 it gives none.

The `PermissionRequest` hook is rejected: the guard already knows the path and the reason, so the exemption belongs there. Its existence also means the guard's ask is not a floor. Any later hook or plugin that answers prompts would switch it off without a sign.

### The Q-098 leak list as a test set

Q-098 is the shelved watch on shipping a global allow list. RAN means no prompt, in default mode:

| Command | No rules | 8 rules and hook | 778 rules | 778 rules and hook |
|---|---|---|---|---|
| `git diff --no-index /dev/null CONFIG/.c*` (reads the login file) | asks | RAN | asks | RAN |
| `git log -1 --output=CONFIG/settings.json` (writes settings) | asks | RAN | RAN | RAN |
| `git status`, `diff`, `log -p`, `show` (run drivers named in the repository's git settings) | RAN | RAN | RAN | RAN |
| `man -l FILE`, `date -f FILE` | asks | asks | RAN | RAN |

- The third row needs no widening at all: Claude Code allows it with no rule. It should leave the leak list.
- **Does a smaller list stand on its own?** In effect, only with the hook: together they gain 10 of the 11 commands the 778 rules gain, and the 8 rules alone gain none. Not in safety: those same `git log` and `git diff` rules carry the two worst leaks. And it gains nothing in `auto` mode. So Q-098 has no reason to wait for a sandbox; it can close if the hook is retired.
- What the auto-mode classifier says to these commands was not measured; that needs a live model.

### Options for the guard

The guard asks only after a web fetch, for files later sessions trust. It reads a shell command as text, so it misses some. **Shell routes that draw no answer from it today**, all replayed in a marked session on this branch's guard: [observed]
- `sed -i` on `skills/NAME/SKILL.md` by its relative path.
- A shell write to a project memory file, unless the command also names hooks, a settings file or `CLAUDE.md`.
- `git checkout REF -- FILE`, `ln -sf`, `curl -o`, unpacking an archive, or copying a whole folder, onto a project's `.claude/` settings or an instruction file. The guard's own notes list most of these gaps (`TODO(A8)`, `TODO(N2)`).

In `auto` mode the classifier still judges most of those commands. Not all: a simple relative `sed -i` or redirect onto a skill in the working folder runs on the permission mode, so neither check sees it (probed on 2.1.357). A redirect or a plain copy that names a settings file is refused.

| # | Option | Of the 67 | What it could let through | What already lets it through |
|---|---|---|---|---|
| G0 | Leave it | 0 | | |
| G1 | The fix in progress (`fix/loops-stuck-on-approval`; you answered "re-dispatch" in Q-506): a subagent's shell command is refused with advice, not asked about | 30, as refusals | Nothing | |
| G2 | Write and Edit get no ask for a file under the session scratchpad or the config dir's `jobs/ID/tmp/`, unless it is in a git worktree checked out there | 37; all 67 with G1 | A planted instruction or settings file in a scratch folder. It could steer, or run commands in, a session started in or below that folder; in these records only this repo's own probes start there. If other jobs' folders are included, also a script that another job runs | A plain shell write for ordinary files; the shell routes above, or a script run by path, for settings and instruction files. A redirect onto another job's script passes the guard |
| G3 | Drop the ask, keep the outright refusals | 67 | An agent steered by a web page edits a skill, `AGENTS.md`, a memory, or the project's own `.claude/` settings and hooks, with nobody asked. Those settings run commands from the working tree at once, before any review. Memories never get one | The shell routes above; for skills, some that no check judges |
| G4 | Refuse in place of every ask | 67, as refusals | Nothing. But it would end any build that edits a skill in a marked session | |

**What still looks at a write once the guard is silent**, in `auto` mode, from writes that ran without an ask here: [observed]

| Write or Edit to | Ran | Judged by |
|---|---|---|
| `jobs/ID/tmp/` (one job) | 23 | A built-in rule. No person, no classifier. In a probe with another job's folder, the classifier |
| `.claude/` inside the scratchpad | 24 | The classifier, every time |
| A skill, `CLAUDE.md` or `AGENTS.md` in the workspace | 88 | The permission mode for 57, the classifier for 31 |
| A memory file | 14 | A built-in rule. No person, no classifier |

So in `auto` mode G2 does end the stop: none of the 47 scratch writes in the first two rows prompted. In other modes Claude Code itself asks about some of these files (probed in `default` and `acceptEdits`).

Two things the table does not show:
- A `CLAUDE.md` in scratch, outside any `.claude/` folder, runs on a built-in rule (one probe). Under G2 nothing would check it before it lands.
- A project's own `.claude/` settings file goes to the classifier in `auto` mode (one probe on the fake API).

Under G3 nothing would check a memory edit before it lands, nor most skill edits. Afterwards `claude-config-audit.sh` scans both, but it reports only hidden characters and text that switches safety off. A plain planted instruction passes it.

## Design choices

Both go to the owner; these are the recommendations and how they were reached. Hard constraints used: H2 (fail closed), H3 (testable in the sandbox). Soft: S1 (no restriction whose bypass is already allowed), S5 (motive first), S6 (a mechanism needs an observable benefit), S10 (spend the owner's attention last).

**The guard: G2 on top of G1.** Path A, one option dominates for this brief's goal.
- G0 fails S10. G4 trades an ask for a dead end.
- G3 passes the hard constraints and is the honest rival: the ask met no protected write here in 30 days, and shell routes pass it. (In belegarth-herald 5 of its 9 asks were on `CLAUDE.md` or memory files, all approved.) It loses because G1 and G2 already remove every recorded stop, so G3 buys nothing more against these records, and on the Write and Edit route it drops the only stop by a person, which for memories and most skill edits is the only stop at all. If it is chosen, keep the ask for a project's own settings and hooks. It would win if skill-editing builds matter more: the cycle now holds those back in any session that has fetched a page, and G2 does not change that.
- Falsifiable: after release, a replay of a marked session should find no ask on a plain scratch path. An ask on a scratch path outside a worktree, or a planted scratch file that a later session loaded, counts against it.
- A cautious variant keeps the ask on any `.claude/` folder inside scratch. It leaves 6 of the 37: the ones that were never approved, held for a median of 28 minutes. So it is not the pick.
- Only `jobs/ID/tmp/` is exempt, not all of `jobs/`: the level above holds Claude Code's own job state, and all 31 stops were under `tmp/`.
- **A worktree in scratch keeps its ask.** Scratch is a place, not proof that a file is thrown away: this repository has merged at least two branches that were checked out in a scratchpad (3ae0a0524, d14102f63), and a skill planted there would reach main. The sign is a regular `.git` file in a folder above; one that cannot be read keeps the ask. A full clone in scratch would not be caught, and its changes still pass review before they merge. None of the 31 job-folder files is in a worktree; the 6 scratchpad folders are gone, so for those it is not confirmed.
- To design in that unit: how to know this session's scratchpad and this session's own job folder from something the agent cannot choose (the guard has no such input today, and in these records the job ID is not the start of the session ID). If the job cannot be known, keep the ask there or state the risk to other jobs' scripts in the merge entry; the path must qualify both as written and with links and `..` resolved, so a skill linked into scratch keeps its ask; and the guard's hard tier is checked first, as for worktrees. Constraint H2 applies to each.

**The auto-approve hook: retire.** Path A for sessions in `auto` mode, on S5 and S6.
- Keeping it with the 8 rules is the widening rival. It saves 10 of 400 in a mode no recorded session uses, and in `auto` mode takes those commands out of the classifier's sight.
- Keeping it unchanged costs nothing to decide, but 1,073 lines track a moving Claude Code, and decision-log rows 53 and 64 each had to revisit it since row 23 wired it in July.
- The fact that would flip it is the owner's: whether they work outside `auto` mode anywhere. The draft says so.

One-line choices:
- Stops are counted from the `permissionDecision` record, not from waits: the brief warns that a long command looks like a wait, and 12 stopped or skipped calls could have been taken for one.
- The sample is of commands that ran, because no approval-type stop exists to sample.
- No permission-mode question is drafted: `auto` is in use, and the only wider mode does not lift a guard ask.

## 4. What each would cost to undo

| Change | To undo | Separate decision? |
|---|---|---|
| Retire the auto-approve hook | `git revert`, then an image release. Settings need no hand edit: the start-up merge drops and adds hook entries by where they live (`hooks/lib/wiring-merge.jq`) | Yes |
| Ship allow rules in `hooks/wiring.json` | `git revert`, a release, **and a hand edit in every project's volume**: the merge never removes a rule the wiring stops carrying | Yes, but useful only with the hook |
| Add rules to one project's settings | Delete the lines | Yes, per project |
| Revert 54f4eb4c | `git revert -m 1`, since it is a merge. It is not in the installed image yet | Moot if the hook is retired |
| G2, scratch exemption | `git revert` and a release | Yes, independent of the hook |
| G3, drop the ask | The same | An alternative to G2 |

## Invariants

- A deny rule wins over a hook's "allow" (the re-test, P1 and P2), so retiring the hook leaves the credentials deny rule as it is. [observed there]
- The guard's outright refusals and Claude Code's `Edit` deny rules are untouched by every option above. [observed: none edits them]
- `web-taint-mark.py` stays wired under every option but G3. [observed: `soft_gate` reads its marker]

## Prior art

- `docs/working/research-2026-12-23-loops-stuck-on-approval.md` on branch `fix/loops-stuck-on-approval`: found the same cause for one session and built G1. Its 23 shell asks and 2 writes are replay answers, some from before the session's first fetch; 20 and 1 really asked. This document counts all sessions and finds the larger write group G1 leaves.
- The guard's worktree exemption (its header, "Worktrees"): the pattern G2 would follow.

## Gotchas

- Failure-pattern grep: FP-016, FP-185, FP-214
  - Command: `grep -inE 'auto-approve|permission|allow.?rule|taint|guard-trusted|prompt' docs/failure-patterns.md`. FP-016 (a test made a live model call) is why every probe uses the fake API. FP-185 is a guard that also caught ordinary work, the case here.
- No `fix(...)` commits on this branch, so no failure-pattern entry is due.
- The corpus replay (`replay.py`) needs absolute hook paths: it changes folder first, and a hook it cannot find reads as "no answer" for every call.
- The guard refused two of this unit's own read-only commands, because they named a settings or hook path beside a redirect. Its advice, a script file run by path, was enough.

## Repeating the count

For each `*.jsonl` under the project's transcript folder: index `tool_use` blocks by `id`, then join each `user` record's `tool_result` on `tool_use_id`. Drop repeated ids (a resumed session copies earlier records). A stop is a record with `permissionDecision.source == "user_temporary"`, or with `toolDenialKind == "user-rejected"` and a guard answer of "ask" on replay. Leave out `AskUserQuestion`, which is a question, not a permission. To replay the guard, set `CC_WEB_TAINT_DIR` to a scratch folder that holds a file named after the `session_id` sent.

## For the dev cycle

**Replace Q-475's body** with the first draft below, and open the second as a new entry. The two are independent. Also:
- Q-098 (the watch on a global allow list) can close if Q-475 is answered [1]. Until then, take the `git status` line off its leak list.
- Decision-log rows 23, 53 and 64 describe the auto-approve hook; an answer of [1] needs a new row that retires it. `README.md`, `guides/bare-host-hook-wiring.md`, `devcontainer-config/Dockerfile` (which installs `shfmt` for it), the comment block in `hooks/wiring.json` and `test/link-claude-home-wiring.bats` name it too.
- `docs/working/feedback/belegarth-herald.md` says an approved prompt leaves no trace. On 2.1.331 and later it does; the feedback guide could give the field name.

### Draft for Q-475

> ### Q-475 · auto-approve-hook-keep-retire-or-narrow
> **Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN
>
> Remove the auto-approve hook, now that everything it approved here in 30 days runs without it?
>
> **If you say no:** the hook stays, narrowed as it is on main. You would not notice a difference.
>
> The hook (`hooks/auto-approve-allowed-commands.sh`) was added in July so that piped and compound commands made of allowed parts would run without asking. Claude Code has since learned to do that itself.
> - **In use:** in 30 days it approved 8 of 65,154 shell commands here. All 8 run without it.
> - **Why so few:** your sessions run in Claude Code's `auto` mode, where a classifier decides instead of asking you. What did stop to ask you came from a different hook, which is the other question.
> - **Outside `auto` mode:** of 400 real commands, 323 would ask. The hook saves none of those with this project's rules, and 10 if it is also given eight rules for `cd`, `ls`, `wc` and reading git.
>
> **What would change the recommendation:** if you work outside `auto` mode in any project, [2] is worth more there.
>
> In the table, "the three leaks" come in with the `cd` and git rules, and there is no sandbox to stop them:
> - `git log --output=FILE` can overwrite a settings file.
> - `git diff --no-index` can read the login file.
> - Going into a folder and running git there runs programs that folder's own git settings name. A downloaded folder could name anything.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | **[1] remove it** (recommended) | The hook, its tests and its wiring go: about 1,800 lines | Reading one merge entry; it reaches you with the next release | Outside `auto` mode, in a project that allows `cd` and `git`, some one-liners ask again. A revert and a release bring it back |
> | **[2] keep it and widen it** | Ship the eight rules to every project | The same, and accepting the three leaks | In `auto` mode those commands skip the classifier. Undoing it means editing each project's settings by hand |
> | **[3] keep it as it is** | No change | None to you. About 0.1 to 0.2 s of hook time on each shell command | About 1,000 lines to keep matched to each Claude Code release, for no effect seen |
>
> - **Read:** `docs/working/research-2026-12-23-auto-approve-widening.md`, sections 2 and 3.
> - **Interim:** the narrowed hook stays on main. Nothing more is changed in it.
> - **If the answer differs:** nothing to undo.

### Draft for a new entry

> ### Q-NNN · write-guard-ask-on-scratch-files
> **Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN
>
> Let the write guard pass scratch files without asking you?
>
> **If you say no:** after any web fetch, agents that write scratch files with certain names or places go on waiting for you.
>
> The write guard (`hooks/guard-trusted-writes.py`) asks before a write to a skill, memory or instruction file once a session has fetched a web page, so that a hostile page cannot plant instructions that later sessions trust.
> - **It is the source of every permission prompt on record here:** 67 in 30 days. None aimed at a file it protects.
> - **30 were shell commands,** two of them held for over an hour. The fix you sent back for a second try (Q-506, builds hanging on an approval nobody sees) turns those into a refusal the agent can work around.
> - **37 were scratch files,** and that fix leaves them. They sat in the session's scratch folder (6, none approved, held 18 to 28 minutes in two stalls) or in a job's own `tmp` folder under `~/.claude/jobs` (31, all approved, half within 34 seconds, the longest after 13 minutes). This question is about these.
> - Allow rules, the auto-approve hook and permission modes cannot lift this ask. A second hook that answers prompts could, but it would have to copy the guard's rules, so the change belongs in the guard.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | **[1] pass scratch files** (recommended) | The guard no longer asks about files the Write and Edit tools put in those two folders, unless a repository worktree is checked out there. An ordinary edit to skills, memories and instruction files elsewhere still asks | Reading one merge entry; it arrives with the next release | A planted settings or instruction file could steer, or run commands in, a session started in or below a scratch folder. As far as these records show, only this repo's own test probes start there. If the guard cannot tell one job's folder from another's, a script that another job runs could be replaced too; a shell command can do that today |
> | **[2] stop asking at all** | The guard keeps its outright refusals and drops every ask | The same | A web page could steer an agent into changing a memory, or most skills, with nothing to stop it first. A project's own settings and hooks, which run commands at once, would be left to the `auto` mode classifier, unless you say to keep the ask for those |
> | **[3] leave it** | No change | A prompt for each such write after a fetch | Agents can wait unseen, as two did: 28 minutes on 2026-12-04 and 18 on 2026-12-23. On 2026-12-09 you were asked 31 times |
>
> - **What the ask is worth:** some shell commands already change these files without it. It is a stop on the ordinary edit route, not a wall.
> - **What only [2] adds:** it frees builds that edit a skill, which the cycle now holds back in any session that has fetched a page. Typing `/clear` in that session ends the hold already.
>
> - **Read:** `docs/working/research-2026-12-23-auto-approve-widening.md`, sections 1 and 3.
> - **Interim:** no change to the guard beyond the fix from Q-506.
> - **If the answer differs:** nothing to undo.

## Files read

Last verified: 2026-12-23
hooks/auto-approve-allowed-commands.sh
hooks/guard-trusted-writes.py
hooks/web-taint-mark.py
hooks/wiring.json
hooks/lib/wiring-merge.jq
hooks/live-verify-gate.sh
hooks/claude-config-audit.sh
hooks/log-usage.sh
hooks/log-usage-post.sh
hooks/batch-feedback-routing-reminder.sh
hooks/dd-routing-reminder.sh
devcontainer-config/link-claude-home.sh
docs/working/research-2026-12-15-permission-premises-retest.md
docs/working/research-2026-12-22-auto-approve-narrowing.md
docs/working/research-2026-12-22-probe-rerun-2-1-354.md
runs/auto-approve-narrowing-2026-12-22/
runs/probe-rerun-2-1-354-2026-12-22/
docs/working/feedback/
docs/working/questions.md
docs/working/watching.md
docs/decisions/log.md
docs/failure-patterns.md
docs/human-author/answers-12-23-26.txt
