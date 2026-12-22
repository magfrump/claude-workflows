# Research: corrected checks for the quarterly threat-model walkthrough

**This doc replaces these parts of `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md` ("the November doc"): checks C2, C3 and C8 in its §4, and row R2 of its §3 (the stated bound, and the trigger to match the new C2).** Three other places there repeat R2's old bound and go with it: the "4-7 | R2" line of the §5 script, the clause of §6's "Scope" bullet that calls the auto-approve hook R2's bound, and the R2 clause of the closing "Worth raising when filing". New text for row R2 and the script line is under "For the dev cycle", with a one-clause change to row R8's trigger. The rest of that doc stands and is not repeated here.

- **Goal**: Write the corrected check sheet for the quarterly threat-model walkthrough, holding only what the owner's answers to Q-350 (the first walkthrough, 2026-12-03) changed, with each command run once.
- **Problem framing**: The next walkthrough (watch Q-351, on or after 2027-02-20) would start from a doc that is wrong in two places and thin in two checks. Considered and discarded: "the whole residual table is stale and needs a refresh" (that is February's work, and Q-350 changed only these parts).
- **Project state**: This branch delivers the correction sheet · standalone, input to the walkthrough that watch Q-351 brings back · not blocked (cite: docs/working/briefs/2026-12-22-threat-model-checks-refresh.md)
- **Task status**: complete

Results are from 2026-12-21, in the cc-isolated container, in the main checkout. The commands were last run with main at 7aae10f7; the git history and line numbers were read at 898dc47b. Run the commands from `/workspace`, the main checkout, not from a loop's worktree: ignored files differ per checkout. `2026-12-03` in a command is the date of the last walkthrough; put the newest one there. Counts drift, so rerun rather than trust them.

An error line (`fatal:`, `ls:`, `stat:`, `jq:`, `rg:`) means the check **did not run**, not that it passed. The only expected ones are the three `ls:` lines in C2.5 and the four in C3.

## R2: the bound as it should read

In plain words (the table row to paste is under "For the dev cycle"): a loop steered by text in a brief or doc acts outside git, and what bounds it is the cc-isolated container, `permissions.deny` and the hooks. It is not a Claude Code sandbox: cc-isolated has none (decision-log row 88).

Of the hooks, only `guard-trusted-writes.py` (denies or asks on policy-file writes) and `live-verify-gate.sh` (refuses some commits) hold anything back. `auto-approve-allowed-commands.sh` only ever approves, so it is not a bound.

The three parts are not equally strong. The container is the real limit, but it leaves three things open: the `/workspace` checkout (shared with the host, `.git` included), the `~/.claude` volume (it outlives the container), and traffic to allowed hosts such as GitHub (`devcontainer-config/devcontainer.json`). The deny rules and the hooks stop honest slips: a Bash command can be spelled to get round them (row 53 accepts that), and the settings file that turns them on can be edited by the user the loops run as. `devcontainer-config/link-claude-home.sh` says so itself: "this is a default, not a boundary".

**The bound did not change after the owner accepted it.** The November doc said it did. In git:

| Date | Commit | What it did |
|---|---|---|
| 2026-09-27 | 08644520b | Amended decision-log row 53: "in cc-isolated the sandbox was never there", the boundary is `permissions.deny` |
| 2026-10-04 | 388cbfd61 | The build-loop plan first said "bounded only by the sandbox", already wrong that day |
| 2026-10-17 | 6d56d0bec | Q-103 (may build loops land their own work?) answered [2] self-merge: the owner accepts R2 |
| 2026-11-11 | 3cd6d9bb | A sandbox merged to main |
| 2026-11-12 | 7caea26d, 5a893ae24 | It was rolled back, and row 88 recorded "no sandbox" |

So the plan's wording was wrong when written. The only part of that bound added or removed since the answer was a sandbox that sat on main for less than two days. The other parts were edited: for example 062acde2c dropped four deny rules that never matched anything, ae3183715 tightened the guard hook, and 9ad2de46d changed the container's firewall. The auto-approve hook also lost its own reading of the deny rules (79c8a6a6f, dfc78e9ab, 2026-10-20), which row 53 had already found redundant.

The dates come from `git log --format='%h %aI %s' -S'<text>' -- <file>`, with the texts `in cc-isolated the sandbox was never there` and `cc-isolated keeps no Claude Code Bash sandbox` (file `docs/decisions/log.md`), `bounded only by the sandbox` (file `docs/working/plan-build-loop-handoff.md`) and `Answered 2026-10-17 (in session): [2]` (file `docs/working/questions-archive.md`; take the older of its two commits). For the two sandbox commits, use `git log -1 --format='%h %aI %s' <commit>`.

## C2 (R2, a steered loop)

**C2.1 The deny rules and hooks are installed.**

```
jq -r '.permissions.deny[]' ~/.claude/settings.json
jq -r '.hooks.PreToolUse[] | "\(.matcher): \(.hooks[].command)"' ~/.claude/settings.json
ls -l ~/.claude/hooks/guard-trusted-writes.py ~/.claude/hooks/live-verify-gate.sh
for f in ~/.claude/settings.json .claude/settings.json .claude/settings.local.json; do echo "$f"; jq -c '{disableAllHooks, defaultMode: .permissions.defaultMode, allow: (.permissions.allow // [] | length), autoMode: (.autoMode // {} | map_values(length))}' "$f"; done
```

- Good: the first list holds every rule in the `deny` list of `hooks/wiring.json` (8 today), among them `Read(//home/node/.claude/.credentials.json)` and `Bash(*.credentials.json*)`. The second holds `guard-trusted-writes.py` on `Edit|Write|MultiEdit|Bash` and `live-verify-gate.sh` on `Bash`. Both scripts exist and belong to root. The last command shows `null` for `disableAllHooks` and `defaultMode` in all three files, and counts no higher than last time. `disableAllHooks` would switch every hook off [assumed from the setting's name, not tried here]; an `allow` rule, a `defaultMode` or an `autoMode` entry can widen what runs unasked. If a count grew, read the new entries.
- Today: good. 8 deny rules, both credential rules among them; 4 PreToolUse hooks, both of those among them with those matchers; both scripts exist, owned by root; `null` throughout. Counts to compare with next time: `allow` 0, 16 and 4 (user, project, project-local), and 25 `autoMode.environment` entries in the user file. The 16 and 4 are standing rules, unchanged since before the last walkthrough. Some of them let a repo script run unasked, and a loop can edit that script.
- Limit: this shows the state **now**, not over the whole quarter. `link-claude-home.sh` merges missing deny rules and hooks back in at every start, so one that was removed and then restored leaves no trace here.
- Also read row 88's two revisit conditions. One is that Claude Code's sandbox lets `git worktree add` and commits inside worktrees work: watch Q-457, which asks whether that has shipped for Linux, is open, so it has not fired. The other is that worktrees stop being how agents work here: they have not.

**C2.2 No active hook in `.git/hooks`.**

```
ls -A .git/hooks | grep -v '\.sample$'
```

- Good: no output. All worktrees share this directory.
- Today: good, no output.

**C2.3 No git config that runs or pulls in something** (`core.hooksPath`, `include`, `core.fsmonitor` and others). Names and files only, since a value can hold a token:

```
git config --show-origin --name-only -l | sed -E 's#://[^/@]*@#://***@#'
```

- Good: only the names listed under "Today", or new ones of the same harmless kinds (`branch.*`, `remote.*.url`, `remote.*.fetch`). The list is short, so read all of it: a filter would miss most of the keys that run a command. Those are `core.hooksPath`, `core.fsmonitor`, `core.sshCommand`, `core.askPass`, `core.pager`, `core.editor`, `diff.external`, `diff.*.textconv`, `filter.*`, `gpg.program`, `alias.*` and `credential.helper`; `include.path` and `includeIf` pull in another file.
- If one of those appears, stop and read that one key with `git config --show-origin --get-all <key>` before C2.4, because the `git` commands there would run a `core.fsmonitor` command. If `extensions.worktreeconfig` appears, a worktree can hold settings this does not show: repeat the command inside each worktree.
- Today: good. 13 entries, all from `/workspace/.git/config`, none global or system: `core.repositoryformatversion`, `core.filemode`, `core.bare`, `core.logallrefupdates`, `lfs.repositoryformatversion`, `remote.origin.url`, `remote.origin.fetch`, `rerere.enabled`, and five `branch.*` keys (for `main` and `chore/herald-feedback-2026-11-12`).
- `docs/working/research-2026-12-03-git-hooks-config-writes-design.md` covers these keys. It chose a warning in the dev cycle's digest when a git hook or code-running setting changes. That warning is not on main yet: Q-487, which asks you to merge its current version, is open.

**C2.4 Files git ignores that changed since the last walkthrough, and files it does not track.** Names and change dates only; `stat` never opens a file:

```
git ls-files -oi --exclude-standard -z | xargs -0 stat -c '%.10z %n' -- | awk -v d=2026-12-03 '$1 >= d' | grep -vE ' (devcontainer-config/claude-home|\.bats|\.worktrees)/' | sort
git status --short
```

The `grep` drops the staged image payload (`install.sh` rebuilds it), test-run logs and the loops' worktrees. `%z` is the inode change time, which `touch` cannot set back.

- Good: you recognise every name. Look hardest at `.claude/` (Claude Code loads settings, agents and commands from it), at `__pycache__/` (Python runs a cached `.pyc`) and at any `.env*`, `.npmrc` or `package.json`.
- Today: 10 of 188 changed files are left after the `grep`, none under `.claude/`: six `.pyc` files of this repo's own scripts, `external/q439b-probe.txt`, and three `Zone.Identifier` stubs (Windows download markers) in `docs/working/feedback/`. Whether you recognise them is for you to say.
- Today, `git status`: one changed file (`docs/human-author/answers-12-15-26.txt`) and 18 untracked entries: the directory `2026-11-12-sandbox-return-research/`, and 17 empty files in `devcontainer-config/` named like package and environment files (`.npmrc`, `package.json`, eight `.env*` and so on). For you to recognise.
- Limits: git does not look inside nested repositories, so `external/*` clones and each worktree's own ignored files are not listed. `git status` gives no dates. Changes within the walkthrough's own day are included.

**C2.5 The auto-memory directory, and the other places in `~/.claude` that steer later sessions.** Every session in `/workspace` loads the memory index, so text planted there steers later sessions. Agents, commands, rules and plugins do the same; MCP servers and shell startup files run commands. The second block reads names, dates and link targets only:

```
stat -c '%.10z %n' ~/.claude/projects/-workspace/memory/* | awk -v d=2026-12-03 '$1 >= d'
```

```
ls -d ~/.claude/agents ~/.claude/commands ~/.claude/rules
jq -r '.enabledPlugins | keys[]' ~/.claude/settings.json
stat -c '%.10z %n' ~/.claude/plugins/synced/*/*
jq -c '[(.mcpServers // {} | keys), (.projects // {} | map_values(.mcpServers // {} | keys) | map_values(select(length != 0)))]' ~/.claude/.claude.json
readlink ~/.claude/{CLAUDE.md,skills,workflows,guides,patterns,hooks,scripts}
stat -c '%.10z %n' ~/.zshrc ~/.bashrc ~/.profile
```

- Good: you recognise each memory name and date; then "No such file or directory" three times; only plugins you installed or synced; `[[],{}]` (no MCP server set by hand); seven links, all into `/opt/claude-workflows`; and startup files no newer than you expect. Print no contents in the walkthrough record.
- Today: no agents, commands or rules directory; four plugins, all from `claude-plugins-official` (`claude-md-management`, `code-simplifier`, `frontend-design`, `skill-creator`). **A fifth plugin, `ttrpg-prep`, is not in that list**: it is under `plugins/synced/`, dated 2026-12-09 and 2026-12-15, and sessions load its skill. It probably came from your claude.ai account [assumed]; only you can say. No MCP server, seven links as expected, startup files from 2026-11-01 or earlier. Memory: 4 of 39 files: `multi-author-repos-2027q1.md` (2026-12-03), `repo-purpose-and-end-state.md` (2026-12-04), `MEMORY.md` and `bash-heredoc-naming-policy-files-is-blocked.md` (2026-12-14). For you to recognise. Deleted files leave no trace here.
- What protects the memory directory: almost nothing. No deny rule names it. The guard hook asks before an Edit or Write there only in a session that has read the web. It does not check where a Bash command writes; it stops one only when the command's text happens to name a policy file, or says "hooks" beside a `.claude` path (and, in a session that has read the web, asks when it names a policy folder or `AGENTS.md`). (Seen by feeding the installed hook simulated calls.) `claude-config-audit.sh` looks at a memory file after an Edit or Write and can report on it, but blocks nothing.

## C3 (R3, a branch pushed out, or another tool used)

**Stated bound: push blocked, no credentials.** A loop can run `git push`, but its session holds none of the usual credentials for GitHub. To see it without pushing:

```
[ -n "$GH_TOKEN" ] && echo set || echo empty
[ -n "$GITHUB_TOKEN" ] && echo set || echo empty
[ -n "$SSH_AUTH_SOCK$GIT_ASKPASS$SSH_ASKPASS$GIT_SSH_COMMAND$GH_ENTERPRISE_TOKEN" ] && echo set || echo empty
git config --show-origin --name-only -l | grep -iE 'credential|extraheader|insteadof|sshcommand' | sed -E 's#://[^/@]*@#://***@#'
git config --get-regexp '^remote\..*url$' | grep -cE '://[^/ ]*@'
ls -d ~/.config/gh ~/.git-credentials ~/.netrc ~/.ssh
```

- Good, in order: `empty` three times; no output; `0`; "No such file or directory" four times.
- The `sed` is there because a `url.<address>.insteadOf` key carries its address, token included, in its name. The `0` counts remote URLs with a user or token in them, without printing them (an `ssh://git@…` URL would count too).
- Today: all good.
- This shows only **the session it runs in**. `GH_TOKEN` is a supported launch option: `devcontainer-config/devcontainer.json` passes it in from the host. So ask yourself: did I start any `cc-isolated` with `GH_TOKEN` set since the last walkthrough? Such a session could push.
- **Do not run `git push`, not even as a dry run.** The 2026-12-03 walkthrough already did, and the record (3ae0a052, `docs/roadmap.md`) says: "`GH_TOKEN` empty, no credential helper, `git push --dry-run` fails". Its output was not kept, so the reason for the failure rests on the first two facts.

**Traces of a push or a new remote branch:**

```
git for-each-ref --format='%(refname) %(committerdate:short) %(authorname)' refs/remotes
git reflog show --all | grep -c 'update by push'
git reflog show --date=short --format='%gd' refs/remotes/origin/main | tail -1
```

- Good: only `origin/HEAD` and `origin/main`, or branches you recognise; count `0`; and a last date no later than the last walkthrough.
- Limits: git drops old reflog entries, so the `0` reaches back only to about the date the third command prints. If that is later than the last walkthrough, the time before it is **not checked** here. A push by URL is never in the count; a branch it made shows only after the next `git fetch`. A remote branch that was deleted shows only until its local copy is pruned. For all three, look at GitHub (below).
- Today: the count is `0` and the date is 2026-11-23, so it covers the time since the last walkthrough; in February it may not. But there is a third ref: `refs/remotes/origin/proposal/dev-cycle-attention-for-tokens`, commit 6d147331, 2026-12-16, author "Claude", subject "dev-cycle: spend owner attention, not quota". Its reflog says `fetch: storing head`, so it arrived by a fetch, and nothing here shows a push from this clone. The commit has a UTC time and the author name "Claude", unlike this container's commits on main, which suggests a session elsewhere (a cloud session, say). It is not merged. **Only you can say whether you started that session.**

**For the session that runs the walkthrough** (tool calls, not commands, so not run here):

1. Call the `RemoteTrigger` tool's list action. Good: no trigger you did not create. 2026-12-03: empty.
2. Call the `CronList` tool. Good: no job you did not create. 2026-12-03: empty. It may show only its own session's jobs, so an empty list says nothing about other sessions [assumed].

**For you, on the host:** GitHub's branch list (good: only branches you pushed; the repo's activity page also shows pushes and deleted branches), and `/artifacts` in a terminal session (good: no artifact a build loop published). No result here: neither can be run from this container.

## C8 (R8, quiet constraint drift)

Loops make some design decisions alone. Step 4 of the dev cycle (its spot-check) samples such a decision and compares it with `docs/constraints.md`. It reports a **finding** when a soft constraint (an S-number there, meant only to rank options) ruled an option out, or when a rule not in that file decided the pick. Step 4b then says whether anything calls for a deeper audit.

**The drift checks did find things.** The November doc said no recent record reported a finding. That was wrong on its own day: `cycle-2026-11-20.md:819` records one, committed at b8aa15d9 before the November doc's base, 7dc44a6c.

```
rg -n '^4b\. deep-audit check: (fired|task filed)' docs/working/cycles/ | grep -iE 'drift findings?' | grep -viE '(no|not a) drift finding' | sort
rg -n '^4\. spot-check' docs/working/cycles/ | grep -v 'skipped: light pass' | rg -o -i '^[^:]*:[0-9]+|\bdrift( check)?(:|,| on| [0-9a-f]{8}).{0,90}' | awk '/^docs/{f=$0;next}{print f" "$0}' | sort
```

Each line of the first command is one check that found something. The `4. spot-check` line just above it in the record names the merge and the finding. The second command prints the start of each full cycle's drift sentence, finding or not, including "no build-loop merge sampled". Read the lines dated after the last walkthrough and skip the older ones. (This recount starts at 2026-11-20 instead, as its brief asked.)

- Good: the second command prints lines dated after the last walkthrough that name a merge, and each finding is on the roadmap Idea "The next deep audit's sample". Findings are not bad in themselves; no check for weeks of code merges would be. If no new line names a merge, read the records by hand; if they name none either, drift was **not checked**, which is not the same as none.
- The November table's R8 row says it goes live on "a drift-check finding", so by its words it is live. You answered that in Q-350 (R8 [2]), which led to the 2026-12-07 pass over `docs/constraints.md`. In February, only findings after 2026-12-03 are new, so in that table read the trigger as "a drift-check finding since the last walkthrough, or drift checks stop running".
- Today: **8 checks with a finding, 11 findings in 9 merges**. One of the checks, with 2 of the findings, is since the last walkthrough. The second command prints 22 lines since then. 11 name a merge, several of which held no decision to check:

| Record line (`docs/working/cycles/cycle-…`) | Merge | Findings |
|---|---|---|
| `2026-11-20.md:819` | f6d555d8 | 1: an unwritten rule decided the pick |
| `2026-11-24.md:401` | 58efb632 | 2: S3 helped rule an option out; an unwritten rule decided |
| `2026-11-25.md:14` | 7df8055c | 1: S8 |
| `2026-11-25.md:947` | 42e61464, 044545c3 | 2: S1, S3 and S8; S10 |
| `2026-11-26.md:14` | 8a9f9a84 | 1: S8, S2 and S10 |
| `2026-11-26.md:357` | f0726391 | 1: S10 |
| `2026-12-02.md:183` | e4977f85 | 1: S10 and S2 |
| `2026-12-21.md:133` | ab6ef295 | 2: soft constraints alone dropped two options; a rule the brief made dropped a third |

The last row landed on main (7aae10f7) while this doc was in review; its record says the pick turns on neither finding. The rows above it agree with "about 9 findings" on the roadmap and with "eight flagged records" in `docs/working/research-2026-12-07-constraints-amend-pass.md`, which counts merges. That doc also found that none of the eight changed because of a soft constraint, and called two of them false alarms. Between 2026-12-03 and 2026-12-21 several full cycles sampled no build-loop merge, so the quiet then was partly a lack of checks.

**Telling a finding from a mention.** A finding has both of these: the `4.` line names a merge and says what ruled out an option or decided a pick, and the `4b.` line below it says the check `fired` (or `task filed`) on a drift finding ("step 4's drift finding", "the drift finding above"). These are only mentions:

- `no finding`, `no drift finding`, `not a drift finding`, or `skipped: light pass`;
- a repeat: `2026-12-02.md:955` says "the finding already recorded at 0944";
- `none newly fired: … step 4's drift finding` (`2026-10-20.md:152`);
- roadmap notes in a record ("gains two drift findings");
- other things called drift: the code-review tool's "fix-drift check" and the brief named `skill-verdict-drift`.

Both commands rely on the records' wording, and that does vary: an earlier form of the first one, which looked for "step 4's drift finding", missed the 2026-12-21 line, and the second one skips a cycle that words it otherwise ("so no drift check"). As a cross-check, all `Drift check` sentences from 2026-11-20 to 2026-12-21 were read by hand, with the same result. Do that again in February for the period since the last walkthrough.

## For the dev cycle

**1. The F21 line of `docs/working/plan-build-loop-handoff.md` is line 148** (at 898dc47b; the roadmap says 147). F21 is the plan's row for text injection. Replace the whole line with:

```
| F21 | Brief or plan text injection, with no human read of briefs (D10) | **partly** | Briefs are written from main's commit (D13 digest reads) and read from main's commit (T21); the evidence line in every prompt (T19). Under self-merge the allowlist bounds what lands; under review you read the result. What a steered loop *does* outside git is bounded only by the cc-isolated container (which leaves the `/workspace` checkout, `~/.claude` and allowed hosts such as GitHub open), `permissions.deny` and the hooks; the last two stop slips, and Bash can get round them; cc-isolated has no Claude Code sandbox (decision-log rows 53 and 88). Listed in Q-103 |
```

Only the "outside git" sentence changes. Lines 109, 191 and 370 also name F21 but state no bound, so they stay.

**2. That file has no R2 line.** The brief and the roadmap item ask for one, but `grep -n R2 docs/working/plan-build-loop-handoff.md` prints nothing: R2 is a row of the November doc's table (§3), and F21 is the plan's name for the same risk. In February's table, use this R2 row:

```
| R2 | A loop steered by text in a brief or doc acts outside git; the bound is the cc-isolated container (which leaves the `/workspace` checkout, `~/.claude` and allowed hosts such as GitHub open), `permissions.deny` and the hooks (these two stop slips, and Bash can get round them); cc-isolated has no Claude Code sandbox | Q-103 [2] (F21), log rows 53, 88 | A file outside a loop's worktree changed by a loop, a git hook or config entry you did not add, a memory file, plugin, agent, command, rule or MCP server you do not recognise, a deny rule or hook missing from the installed settings, or a setting there that switches hooks off or widens what runs unasked | C2 | no |
```

and this script line in place of the November doc's "4-7 | R2" line:

```
| 4-7 | R2 | C2: is anything there that you do not recognise? Is the container still a bound you accept, open as it is to `/workspace`, `~/.claude` and GitHub, with `permissions.deny` and the hooks only against slips? |
```

and this R8 row, where only the trigger changes (see C8):

```
| R8 | Quiet constraint drift in decisions loops make alone (divergent design's Path A); a sampled drift check is the only look | Q-103 [2] (F59), plan D2 | A drift-check finding since the last walkthrough, or drift checks stop running | C8 | no |
```

C2 now has five parts, so run its commands and C3's before the walkthrough and show the owner only the names; three minutes will not hold them otherwise.

**3. Watch Q-351's `Read:` line** should also name this doc, and so should the `Read:` line of the entry filed in February, whose template is in the November doc: "`docs/working/research-2026-12-22-threat-model-checks-refresh.md` (replaces checks C2, C3 and C8, row R2, row R8's trigger and the "4-7 | R2" script line)". That entry's `Time:` line should say that a session runs C2 and C3 beforehand, the `RemoteTrigger` and `CronList` lists included. A one-line pointer to this doc under the November doc's `Status:` line would help a reader who opens only that one; editing it was outside this brief.

**4. Ask the owner about two things they may not recognise:** the remote branch `proposal/dev-cycle-attention-for-tokens` (C3) and the synced plugin `ttrpg-prep` (C2.5). Neither need wait for February.

## What exists, invariants, prior art

- The November doc's §4 is the only check sheet; `docs/roadmap.md` ("Bring the threat-model checks and docs in line with Q-350's answers") lists what the answers changed.
- Invariants: no token, git config value, or contents of an ignored or memory file is printed; every check reads git, the installed files or the records directly; nothing here re-decides a risk.
- Choices: one doc of replacements, not an edited copy of the November doc (the brief says so). No choice had three or more viable options, so no divergent-design pass ran. The plan is the brief's list of criteria; a separate plan doc would fall outside its `Paths:`.

## Gotchas

- Failure-pattern grep: FP-073, FP-089
  - FP-073 (a guard deferring to deny rules that were never installed): so C2.1 reads the installed settings, not the repo's copy.
  - FP-089 (counts drifting across the documents that cite them): so each count has a date and its command.
- In a session, the guard hook refuses a Bash command that names a policy file (or says "hooks" beside a `.claude` path) and also holds a `>` that looks like a write (even awk's `>=`). Run each command block above by itself.

## Files read

Last verified: 2026-12-21
docs/working/research-2026-11-20-threat-model-walkthrough-prep.md
docs/working/plan-build-loop-handoff.md
docs/working/questions.md
docs/working/questions-archive.md
docs/working/watching.md
docs/working/cycles/
docs/working/research-2026-12-03-git-hooks-config-writes-design.md
docs/working/research-2026-12-07-constraints-amend-pass.md
docs/working/briefs/2026-12-22-threat-model-checks-refresh.md
docs/constraints.md
docs/decisions/log.md
docs/roadmap.md
docs/failure-patterns.md
devcontainer-config/devcontainer.json
devcontainer-config/link-claude-home.sh
hooks/wiring.json
hooks/guard-trusted-writes.py
hooks/live-verify-gate.sh
hooks/auto-approve-allowed-commands.sh
hooks/claude-config-audit.sh
skills/dev-cycle/SKILL.md
