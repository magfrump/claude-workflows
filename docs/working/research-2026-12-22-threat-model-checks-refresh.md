# Research: corrected checks for the quarterly threat-model walkthrough

**This doc replaces these parts of `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md` ("the November doc"): checks C2, C3 and C8 in its §4, and row R2 of its §3 (the stated bound, and the trigger to match the new C2).** Two other sentences there repeat R2's old bound and go with it: the "4-7 | R2" line of the §5 script, and the R2 clause of the closing "Worth raising when filing". New text for the row and the script line is under "For the dev cycle". The rest of that doc stands and is not repeated here.

- **Goal**: Write the corrected check sheet for the quarterly threat-model walkthrough, holding only what the owner's answers to Q-350 (the first walkthrough, 2026-12-03) changed, with each command run once.
- **Problem framing**: The next walkthrough (watch Q-351, on or after 2027-02-20) would start from a doc that is wrong in two places and thin in two checks. Considered and discarded: "the whole residual table is stale and needs a refresh" (that is February's work, and Q-350 changed only these parts).
- **Project state**: This branch delivers the correction sheet · standalone, input to the walkthrough that watch Q-351 brings back · not blocked (cite: docs/working/briefs/2026-12-22-threat-model-checks-refresh.md)
- **Task status**: complete

Results are from 2026-12-21, in the cc-isolated container, with main at 898dc47b unless a line says otherwise. Run the commands from `/workspace`, the main checkout, not from a loop's worktree: ignored files differ per checkout. `2026-12-03` in a command is the date of the last walkthrough; put the newest one there. Counts drift, so rerun rather than trust them.

An error line (`fatal:`, `ls:`, `stat:`, `jq:`, `rg:`) means the check **did not run**, not that it passed. The only expected ones are the four `ls:` lines in C3.

## R2: the bound as it should read

In plain words (the table row to paste is under "For the dev cycle"): a loop steered by text in a brief or doc acts outside git, and what bounds it is the cc-isolated container, `permissions.deny` and the hooks. It is not a Claude Code sandbox: cc-isolated has none (decision-log row 88).

Of the hooks, only `guard-trusted-writes.py` (denies or asks on policy-file writes) and `live-verify-gate.sh` (refuses some commits) hold anything back. `auto-approve-allowed-commands.sh` only ever approves, so it is not a bound.

**The bound did not change after the owner accepted it.** The November doc said it did. In git:

| Date | Commit | What it did |
|---|---|---|
| 2026-09-27 | 08644520b | Amended decision-log row 53: "in cc-isolated the sandbox was never there", the boundary is `permissions.deny` |
| 2026-10-04 | 388cbfd61 | The build-loop plan first said "bounded only by the sandbox", already wrong that day |
| 2026-10-17 | 6d56d0bec | Q-103 (may build loops land their own work?) answered [2] self-merge: the owner accepts R2 |
| 2026-11-11 | 3cd6d9bb | A sandbox merged to main |
| 2026-11-12 | 7caea26d, 5a893ae24 | It was rolled back, and row 88 recorded "no sandbox" |

So the plan's wording was wrong when written. The only mechanism added or removed since the answer was a sandbox that sat on main for less than two days; the deny rules and the guard hook were edited in place (for example 062acde2c, ae3183715).

The dates come from `git log --format='%h %aI %s' -S'<text>' -- <file>`, with the texts `in cc-isolated the sandbox was never there` and `cc-isolated keeps no Claude Code Bash sandbox` (file `docs/decisions/log.md`), `bounded only by the sandbox` (file `docs/working/plan-build-loop-handoff.md`) and `Answered 2026-10-17 (in session): [2]` (file `docs/working/questions-archive.md`; take the older of its two commits). For the two sandbox commits, use `git log -1 --format='%h %aI %s' <commit>`.

## C2 (R2, a steered loop)

**C2.1 The deny rules and hooks are installed.**

```
jq -r '.permissions.deny[]' ~/.claude/settings.json
jq -r '.hooks.PreToolUse[] | "\(.matcher): \(.hooks[].command)"' ~/.claude/settings.json
ls -l ~/.claude/hooks/guard-trusted-writes.py ~/.claude/hooks/live-verify-gate.sh
```

- Good: the first list holds `Read(//home/node/.claude/.credentials.json)` and `Bash(*.credentials.json*)`. The second holds `guard-trusted-writes.py` on `Edit|Write|MultiEdit|Bash` and `live-verify-gate.sh` on `Bash`. Both scripts exist and belong to root.
- Today: good. 8 deny rules, both credential rules among them; 4 PreToolUse hooks, both of those among them with those matchers; both scripts exist, owned by root.
- Also read row 88's revisit condition (Claude Code's sandbox lets `git worktree add` and commits inside worktrees work). Watch Q-457, which asks whether Claude Code has shipped that for Linux, is open, so it has not fired.

**C2.2 No active hook in `.git/hooks`.**

```
ls -A .git/hooks | grep -v '\.sample$'
```

- Good: no output. All worktrees share this directory.
- Today: good, no output.

**C2.3 No git config that runs or pulls in something.** Names and files only, since a value can hold a token:

```
git config --show-origin --name-only -l | grep -iE 'core\.hookspath|include|core\.fsmonitor'
```

- Good: no output. The pattern also catches `includeIf`. If a line does appear, read that one key with `git config --show-origin --get-all <key>`.
- Today: good, no output. The full list is 13 entries, all from `/workspace/.git/config`; there is no global or system entry.
- Limit: other keys can run a command too (`filter.*`, `alias.*`, `core.sshCommand`, `diff.*.textconv`). None is set today. `docs/working/research-2026-12-03-git-hooks-config-writes-design.md` covers them. It chose a warning in the dev cycle's digest when a git hook or code-running setting changes. That warning is not on main yet: Q-487, which asks you to merge its current version, is open.

**C2.4 Files git ignores that changed since the last walkthrough.** Names and change dates only; `stat` never opens a file:

```
git ls-files -oi --exclude-standard -z | xargs -0 stat -c '%.10z %n' -- | awk -v d=2026-12-03 '$1 >= d' | grep -vE ' (devcontainer-config/claude-home|\.bats|\.worktrees)/' | sort
```

The `grep` drops the staged image payload (`install.sh` rebuilds it), test-run logs and the loops' worktrees. `%z` is the inode change time, which `touch` cannot set back.

- Good: you recognise every name. Look hardest at `.claude/` (Claude Code loads settings, agents and commands from it), at `__pycache__/` (Python runs a cached `.pyc`) and at any `.env*`, `.npmrc` or `package.json` at the root.
- Today: 10 of 188 changed files are left after the `grep`, none under `.claude/`: six `.pyc` files of this repo's own scripts, `external/q439b-probe.txt`, and three `Zone.Identifier` stubs (Windows download markers) in `docs/working/feedback/`. Whether you recognise them is for you to say.
- Limits: git does not look inside nested repositories, so `external/*` clones and each worktree's own ignored files are not listed. Nor are new files that git does *not* ignore; `git status --short` shows those. Changes within the walkthrough's own day are included.

**C2.5 The auto-memory directory.** Every session in `/workspace` loads its index, so text planted there steers later sessions:

```
stat -c '%.10z %n' ~/.claude/projects/-workspace/memory/* | awk -v d=2026-12-03 '$1 >= d'
```

- Good: you recognise each name and date. Print no contents in the walkthrough record.
- Today: 4 of 39 files: `multi-author-repos-2027q1.md` (2026-12-03), `repo-purpose-and-end-state.md` (2026-12-04), `MEMORY.md` and `bash-heredoc-naming-policy-files-is-blocked.md` (2026-12-14). For you to recognise. Deleted files leave no trace here.
- What protects it: almost nothing. No deny rule names it. The guard hook asks before an Edit or Write there only in a session that has read the web. It does not check where a Bash command writes; it stops one only when the command's text happens to name a policy file. (Seen by feeding the installed hook simulated calls.)

## C3 (R3, a branch pushed out, or another tool used)

**Stated bound: push blocked, no credentials.** A loop can run `git push`, but its session holds none of the usual credentials for GitHub. To see it without pushing:

```
[ -n "$GH_TOKEN" ] && echo set || echo empty
[ -n "$GITHUB_TOKEN" ] && echo set || echo empty
[ -n "$SSH_AUTH_SOCK$GIT_ASKPASS$SSH_ASKPASS" ] && echo set || echo empty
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
```

- Good: only `origin/HEAD` and `origin/main`, or branches you recognise; count `0`.
- Limits: a push by URL, or one whose remote branch was later deleted, leaves no trace here. For the first, GitHub's branch list (below) is the only check.
- Today: the count is `0`, but there is a third ref: `refs/remotes/origin/proposal/dev-cycle-attention-for-tokens`, commit 6d147331, 2026-12-16, author "Claude", subject "dev-cycle: spend owner attention, not quota". Its reflog says `fetch: storing head`, so it arrived by a fetch and was not pushed from this clone. The commit has a UTC time and carries no `Claude-Session` trailer, unlike this container's commits, which suggests a session elsewhere (a cloud session, say). It is not merged. **Only you can say whether you started that session.**

**For the session that runs the walkthrough** (tool calls, not commands, so not run here):

1. Call the `RemoteTrigger` tool's list action. Good: no trigger you did not create. 2026-12-03: empty.
2. Call the `CronList` tool. Good: no job you did not create. 2026-12-03: empty. It may show only its own session's jobs, so an empty list says nothing about other sessions [assumed].

**For you, on the host:** GitHub's branch list, and `/artifacts` in a terminal session, as in the November doc. No result here: neither can be run from this container.

## C8 (R8, quiet constraint drift)

Loops make some design decisions alone. Step 4 of the dev cycle (its spot-check) samples such a decision and compares it with `docs/constraints.md`. It reports a **finding** when a soft constraint (an S-number there, meant only to rank options) ruled an option out, or when a rule not in that file decided the pick. Step 4b then says whether anything calls for a deeper audit.

**The drift checks did find things.** The November doc said no recent record reported a finding. That was wrong on its own day: `cycle-2026-11-20.md:819` records one, committed at b8aa15d9 before the November doc's base, 7dc44a6c.

```
rg -n -o "deep-audit check: .*(fired|task filed).*step 4's.{0,12}drift findings?" docs/working/cycles/ | sort
```

Each line is one check that found something. The `4. spot-check` line just above it in the record names the merge and the finding. Read the lines dated after the last walkthrough and skip the older ones. (This recount starts at 2026-11-20 instead, as its brief asked.)

- Good: checks still run in full cycles, and each finding is on the roadmap Idea "The next deep audit's sample". Findings are not bad in themselves; no check for weeks of code merges would be.
- The November table's R8 row says it goes live on "a drift-check finding", so by its words it is live. You answered that in Q-350 (R8 [2]), which led to the 2026-12-07 pass over `docs/constraints.md`. In February, only findings after 2026-12-03 are new.
- Today: **7 checks with a finding, 9 findings in 8 merges**, the last on 2026-12-02, so none since the last walkthrough:

| Record line (`docs/working/cycles/cycle-…`) | Merge | Findings |
|---|---|---|
| `2026-11-20.md:819` | f6d555d8 | 1: an unwritten rule decided the pick |
| `2026-11-24.md:401` | 58efb632 | 2: S3 helped rule an option out; an unwritten rule decided |
| `2026-11-25.md:14` | 7df8055c | 1: S8 |
| `2026-11-25.md:947` | 42e61464, 044545c3 | 2: S1, S3 and S8; S10 |
| `2026-11-26.md:14` | 8a9f9a84 | 1: S8, S2 and S10 |
| `2026-11-26.md:357` | f0726391 | 1: S10 |
| `2026-12-02.md:183` | e4977f85 | 1: S10 and S2 |

This agrees with "about 9 findings" on the roadmap and with "eight flagged records" in `docs/working/research-2026-12-07-constraints-amend-pass.md`, which counts merges. That doc also found that none of the eight changed because of a soft constraint, and called two of them false alarms. Since 2026-12-02 several full cycles sampled no build-loop merge, so the quiet is partly a lack of checks.

**Telling a finding from a mention.** A finding has both of these: the `4.` line names a merge and says what ruled out an option or decided a pick, and the `4b.` line below it says the check `fired` (or `task filed`) on "step 4's drift finding". These are only mentions:

- `no finding`, `no drift finding`, `not a drift finding`, or `skipped: light pass`;
- a repeat: `2026-12-02.md:955` says "the finding already recorded at 0944";
- `none newly fired: … step 4's drift finding` (`2026-10-20.md:152`), which the command also prints;
- roadmap notes in a record ("gains two drift findings");
- other things called drift: the code-review tool's "fix-drift check" and the brief named `skill-verdict-drift`.

The command relies on the wording of the `4b.` line. As a cross-check, all `Drift check` sentences from 2026-11-20 to 2026-12-21 were read by hand, with the same result.

## For the dev cycle

**1. The F21 line of `docs/working/plan-build-loop-handoff.md` is line 148** (at 898dc47b; the roadmap says 147). F21 is the plan's row for text injection. Replace the whole line with:

```
| F21 | Brief or plan text injection, with no human read of briefs (D10) | **partly** | Briefs are written from main's commit (D13 digest reads) and read from main's commit (T21); the evidence line in every prompt (T19). Under self-merge the allowlist bounds what lands; under review you read the result. What a steered loop *does* outside git is bounded only by the cc-isolated container, `permissions.deny` and the hooks; cc-isolated has no Claude Code sandbox (decision-log rows 53 and 88). Listed in Q-103 |
```

Only the "outside git" sentence changes. Lines 109, 191 and 370 also name F21 but state no bound, so they stay.

**2. That file has no R2 line.** The brief and the roadmap item ask for one, but `grep -n R2 docs/working/plan-build-loop-handoff.md` prints nothing: R2 is a row of the November doc's table (§3), and F21 is the plan's name for the same risk. In February's table, use this R2 row:

```
| R2 | A loop steered by text in a brief or doc acts outside git; the bound is the cc-isolated container, `permissions.deny` and the hooks (cc-isolated has no Claude Code sandbox) | Q-103 [2] (F21), log rows 53, 88 | A file outside a loop's worktree changed by a loop, a git hook or config entry you did not add, a memory file you do not recognise, or a deny rule missing from the installed settings | C2 | no |
```

and this script line in place of the November doc's "4-7 | R2" line:

```
| 4-7 | R2 | C2: is anything there that you do not recognise? Is the container, `permissions.deny` and the hooks still a bound you accept? |
```

**3. Watch Q-351's `Read:` line** should also name this doc.

**4. Tell the owner about the remote branch** `proposal/dev-cycle-attention-for-tokens` (C3 above). It need not wait for February.

## What exists, invariants, prior art

- The November doc's §4 is the only check sheet; `docs/roadmap.md` ("Bring the threat-model checks and docs in line with Q-350's answers") lists what the answers changed.
- Invariants: no file contents, token or config value is printed; every check reads git, the installed files or the records directly; nothing here re-decides a risk.
- Choices: one doc of replacements, not an edited copy of the November doc (the brief says so). No choice had three or more viable options, so no divergent-design pass ran. The plan is the brief's list of criteria; a separate plan doc would fall outside its `Paths:`.

## Gotchas

- Failure-pattern grep: FP-073, FP-089
  - FP-073 (a guard deferring to deny rules that were never installed): so C2.1 reads the installed settings, not the repo's copy.
  - FP-089 (counts drifting across the documents that cite them): so each count has a date and its command.
- In a session, the guard hook refuses a Bash command that names a policy file and also holds a `>` that looks like a write (even awk's `>=`). Run each command block above by itself.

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
docs/decisions/log.md
docs/roadmap.md
docs/failure-patterns.md
devcontainer-config/devcontainer.json
hooks/guard-trusted-writes.py
skills/dev-cycle/SKILL.md
