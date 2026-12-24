# Research: background agents held by the write guard's ask

- **Goal**: A background build loop or reviewer no longer hangs because the write guard asks, about a shell command, for an approval nobody sees; the guard protects the same files as before.
- **Problem framing**: The guard's ask is right to stop a shell command it cannot read, and wrong to wait for an answer where nobody is looking. Considered and discarded: "the guard should read the command's real target" (that lowers the number of asks, but every command it still cannot read would hang as today).
- **Project state**: this branch delivers the guard change, its tests and its guide text · standalone fix of the roadmap item "stop build loops hanging on an approval nobody sees" · not blocked (cite: docs/working/briefs/2026-12-23-loops-stuck-on-approval.md)
- **Task status**: done, waiting for the owner's merge (see "Review state")

## Summary

- **Pick:** when the call comes from a subagent, the guard refuses a shell command it would have asked about, and says how to go on. The main thread is asked as before. Path A of divergent design: one option dominates.
- **Why it is safe:** a refusal lets nothing through. No command that is stopped today passes.
- **Why it works:** the hook's input carries `agent_id` for a subagent's call and only then. A run of the real Claude Code 2.1.357 shows it for a background agent.
- **What it costs:** a refused agent spends one more turn, by splitting the command. The owner can no longer approve such a shell command from a subagent; a real edit of a policy file goes through Edit or Write, which still asks.
- **What it leaves:** that Edit or Write ask can itself wait unseen. See "What else can hang a background agent".

## What exists

- `hooks/guard-trusted-writes.py`, `bash_targets`: a command with a write of any kind (`WRITE_PRIMITIVE`) that names a hard policy file is `hard` (denied); one that names a soft one (`SOFT_FRAG`: a path below `.claude/skills`, `memories`, `commands` or `agents`, a `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md` or `.mdc` name) is `soft`. [observed]
- `soft_gate` asks when the session's web marker exists or cannot be read, for Bash and for the file tools. Nothing in the hook reads who is calling. [observed]
- `hooks/web-taint-mark.py` writes one marker per `session_id`. A subagent's calls carry the parent's id, so one fetch marks everyone (the live run below; the guide had this as "not verified" for the Agent tool). [observed]
- Claude Code 2.1.357 describes `agent_id` in its hook input as "Present only when the hook fires from within a subagent ... Absent for the main thread, even in --agent sessions. Use this field (not agent_type) to distinguish subagent calls". [observed, in the installed binary]

### Measured

A replay of the Bash, Edit, Write and MultiEdit calls of session 2d0ab6ea's subagents (those in transcript rows with a timestamp) through the image's guard, with that session's marker (the calls' waits are from the transcripts, which include the time a command ran):

| | under 1 min | 1 to 10 min | over 10 min |
|---|---|---|---|
| Bash, ask | 5 | 6 | 12 |
| Write, ask | 1 | 0 | 1 |

- The 12 are the brief's 12. Some of the short ones came before the session's first fetch, so they were not asked at the time.
- I read the write and name lines of all 23 Bash commands. None writes a policy file. Four hold no write at all: `/home/node/...` followed by ` -c` (as in `cat <skill> | head -c 29000`) reads to `WRITE_PRIMITIVE` as `node -c`.
- The main thread's 324 calls in the same session: no ask.

### Reproduction

`bats test/hooks/guard-subagent-deny.bats`. On the guard at 8077cfd5 the brief's three shapes ask with an `agent_id`, and the first case fails at the first of them (5 of the 8 cases fail there; the other 3 pin what must not change).

## Invariants

- A hard target is never asked about, only denied or deferred (header, #39344). [observed]
- No command that asks today may pass in silence. [brief, criterion 3]
- In an unmarked session nothing changes. [observed, pinned by tests]
- An unreadable marker state stops the call and names the error (H2). [observed]

## What the ask protects

Web text that turns an agent into changing a file later sessions trust: a skill, a memory, a command, an agent file, `CLAUDE.md`, `AGENTS.md`, `.mdc`. These ways of writing one must still be stopped, and each is pinned (`real_writes` in the new test file): the plain path, the target in a variable, its folder in a variable, a symlink made in the same command, `cd` into the folder, `bash -c`, `eval`, inline `python3 -c`, `tee`, `sed -i`, `cp`, and a bare `AGENTS.md`, `CLAUDE.md` or `.mdc` after a space. (With no space, as in `echo x >CLAUDE.md`, a bare name was never stopped: see the bypass table.)

## Gotchas

- Failure-pattern grep: FP-055, FP-073, FP-127, FP-185, FP-203 (see Prior failures)
- The guard refused one of my own commands while I measured (a `sed -i` on a scratch file beside a hook path), and its text was enough to go on in one turn. That is the behaviour this change gives subagents.

### Prior failures

- FP-055, FP-127, FP-185: guards that also caught ordinary work. The fix each time narrowed the guard. Here narrowing is the weaker choice; see option 1 below.
- FP-073: the guard deferred to deny rules nobody had wired. This change defers to nothing.
- FP-203: a reason built from raw JSON raised, and exit 1 blocks nothing. `agent_id` is only tested for truth here, never formatted.
- Not a numbered pattern: the Q-048 exemption (an owner answer that let shell writes into worktrees under `.claude/` pass) was withdrawn after three review passes each found a way round it (`docs/reviews/code-review-rubric-2026-09-23-ans-guard-q048-q050.md`).

## Divergent design

Prior pruning grep (`Pruned candidates` in `docs/decisions/`, for guard, hook, ask, taint, prompt): 014's "[4] deny-with-guidance hook: dominated by the post-failure hint hook, predicting denials duplicates settings". Revived in part: this deny duplicates no setting, and a prompt nobody answers never reaches a post-failure hook.

### Candidates

0. Leave it.
1. Decide on the write's target where every target in the command can be read; ask where one cannot.
2. Refuse, naming the way round, when the caller is a subagent; ask on the main thread.
3. Keep the guard; stop the review texts from naming installed skill paths.
4. Mark only the agent that fetched.
5. 1 and 2 together.
6. Refuse for everybody, main thread included.
7. Expire the mark after some time.
8. Let the ask time out into a refusal.
9. Allow, and check the policy files for changes afterwards.
10. Give fetches to a separate session, so loops are never marked.
11. A real shell parser with a sandboxed write set (ideal if effort were free).

Health check: 1, 5 and 11 read the command; 2, 6 and 8 change the answer; 4, 7 and 10 change the mark; 3 changes the callers; 9 moves the check. No gap found.

### Constraints

- **C1** hard (brief): nothing asked about today passes unless its target is shown not to be protected. success: every `real_writes` shape gives ask or deny.
- **C2** hard (brief): a background agent does not wait on this rule. success: a replay over the session's transcripts with `agent_id` set finds no Bash ask.
- **C3** hard (repo H2): unknown input narrows. success: an unreadable marker gives ask or deny, and an absent `agent_id` gives today's ask.
- **C4** hard (repo H3): tested without a live session. success: the bats file passes in the sandbox.
- **C5** soft (repo S1): friction in proportion. **C6** soft (repo S8, S3): small, no second mechanism. **C7** soft (repo S10): no new chore for the owner.

### Match

| # | C1 | C2 | C3 | C4 | C5 | C6 | C7 |
|---|---|---|---|---|---|---|---|
| 0 | ✓ | ✗ | ✓ | ✓ | ✗ | ✓ | ✗ |
| 1 | ~ | ✗ | ~ | ✓ | ✓ | ✗ | ~ |
| 2 | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ |
| 3 | ✓ | ✗ | ✓ | ✗ | ✓ | ~ | ~ |
| 4 | ⚠ | ✗ | ~ | ✓ | ✓ | ~ | ✓ |
| 5 | ~ | ✓ | ~ | ✓ | ✓ | ✗ | ✓ |
| 6 | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | ~ |
| 7 | ⚠ | ✗ | ~ | ✓ | ~ | ✓ | ✓ |
| 8 | ✓ | ~ | ✓ | ✗ | ~ | ✗ | ✓ |
| 9 | ⚠ | ✓ | ✗ | ✓ | ✓ | ✗ | ~ |
| 10 | ✓ | ~ | ✓ | ✗ | ✗ | ✗ | ✗ |
| 11 | ~ | ✗ | ~ | ~ | ✓ | ✗ | ✓ |

- 1 and 11 fail C2: a command they cannot read still asks, and the held commands mostly write to `$S/...` and then run what they wrote.
- 3 fails C2: a commit message or a `grep` names these files without any brief telling it to.
- 4 fails C1: the fetching agent's report carries the web text to its parent, which is then unmarked.
- 7 fails C1: old web text is still in the context. 8 is not a hook's to do: the hook has answered by then.

Survivors: 2, 5, 6.

### Tradeoff

| # | Effort | Risk | Hard met | Key downside |
|---|---|---|---|---|
| 2 ★ | ~40 lines | low | 4/4 | one extra turn per refused command |
| 5 | ~200 lines | high | 3/4, C1 unproven | a shell reader inside an enforcement file |
| 6 | ~30 lines | low | 4/4 | the owner loses an ask that works |

- **2, falsifiable:** if chosen, a replay at the first cycle after a release finds no subagent Bash call asked by this rule, and Claude Code still sends `agent_id`; counter-evidence is one such call, a held one in the new transcripts, or an agent that retries the refused command unchanged and stops.
- **Boring alternative** (on 5): 2 alone removes every hang. 5 saves about 20 extra turns in a session as busy as the measured one. That does not pay for a parser of the kind Q-048 had to withdraw.
- **Invert** (on 2): the best case for asking is an owner at the desk with a foreground subagent. `agent_id` does not tell foreground from background, so that owner loses the ask for shell commands. The way round costs a turn, and a real edit still asks by Edit or Write.
- **Failure-driven** (on 2): a refused agent might write a script to get past the guard. A script run by path is not seen by the guard today either (its `TODO(A8)` note); the text says a script must not change these files either.

**Path A**, over 80% confident: option 2. Revisit if the replay finds a refused agent stopping its loop, if Claude Code drops or renames `agent_id`, or if more than 50 commands a session are refused.

### Smaller choices

- **Edit, Write and MultiEdit keep the ask in a subagent.** Two options, so no matrix. There the path is known. The ask also catches scratch files and fixtures below a folder named like a policy folder, which Q-515 (an open question to the owner: whether the guard should let scratch files pass) is about. For a real policy file, a refusal would end any loop that edits a skill in a marked session with no way for the owner to say yes. It would also push the agent to `sed -i` on `skills/x/SKILL.md`, which the guard does not see in a checkout, so the refusal would weaken the protection. The cost is that such an ask can wait unseen, on every edit of a build whose job is a skill (next section). It is the owner's to change, and Q-515 already puts these prompts to them, so this unit asks nothing more.
- **`agent_id`, not `agent_type`:** a main thread started with `--agent` has a type and an owner at the screen.
- **New test file:** `guard-trusted-writes.bats` has over 1,500 lines.
- **No decision-log row:** the merge entry holds the choice and this document the reasons.

## Plan

1. The failing tests (`test/hooks/guard-subagent-deny.bats`).
2. `soft_gate` takes the caller; a subagent's Bash command gets `deny` and its own text. Header updated.
3. The guides, the README line and the marker's docstring; one failure-pattern entry.
4. The live run, kept under `runs/guard-subagent-deny-2026-12-23/`.
5. pr-prep's review-fix loop.

Order: 1 → 2 → [3, 4] → 5. One session, so no checkpoint file. Failure modes and their guards are the pre-mortem's. Architecture review: not triggered (one hook).

**Rollback:** `git revert` of this branch's merge commit, then an image release (a bare host re-runs `install.sh`). The change keeps no state.

## Pre-mortem

It is June 2027 and the change failed. What happened?

1. **The field went away.** A release renamed `agent_id`. Subagents were asked again and loops hung as before; nothing else broke. Guard: absent means ask, never pass; the live run can be repeated on a new release.
2. **Loops stopped instead of hanging.** An agent read the refusal as "this task is forbidden" and ended its work. Guard: the text says what to do next, and the shapes split as it says get no opinion (a test).
3. **The refusal taught a way past the guard.** An agent that meant to change a skill wrote a script and ran it. Guard: the text sends a real edit to Edit or Write and says Bash must not change the file by a script either. The gap is older than this change and stays.
4. **A hard rule went soft.** The new branch ran before the hard check. Guard: it sits inside the soft branch; a test pins the hard text in a subagent.

### Bypass families

| Family | Covered? |
|---|---|
| Target spelled by variable, `cd`, symlink made in the command, nested shell, inline interpreter | Yes, stopped as today, in both callers (pinned) |
| A main-thread call that looks like a subagent's | Only narrows: it is refused, not asked |
| A subagent's call that lacks `agent_id` (a new kind of agent, a new release) | Yes: asked, as today |
| Two commands: write a scratch file, then have something unseen write the policy file (a script by path, `ln -s` first, `git checkout`) | No, as today (`TODO(A8)`); out of this change |
| A name the text rules miss (`skil""ls`, a glob) | No, as today (`TODO(N2)`) |
| A redirect with no space before a bare `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` (`echo x >CLAUDE.md`) | No, as on main, for either caller (found in the last review pass; see "For the dev cycle") |
| The marker removed or unreadable | Unreadable: stopped. Removed by the agent: not covered, as today |
| A hostile loop that sets out to get past the guard | Out of scope (S1) |

No family is newly open.

## What else can hang a background agent

From the hooks and settings in this repo:

- **This guard's ask on Edit, Write or MultiEdit** for a soft policy file in a marked session. One Write waited 17.7 minutes in the measured session, on a test fixture named `.claude/settings.json`.
  - **A build that edits a skill meets it on every edit** once any agent in the session has fetched a page (the dev cycle's orchestrator reported this during the build, and I repeated it on the image's guard and on this branch's). In a checkout, an Edit asks for `skills/dev-cycle/SKILL.md`, `skills/code-review/references/rubric.md`, `CLAUDE.md`, `AGENTS.md` and `global-instructions/CLAUDE.md`. It gets no opinion for `hooks/guard-trusted-writes.py`, `test/hooks/guard-trusted-writes.bats`, `workflows/pr-prep.md` and `devcontainer-config/cc-sni-proxy.py`, nor for any of the nine in a session that fetched nothing. This branch does not change that.
- **Claude Code's own prompt for a Bash command no rule allows.** `hooks/wiring.json` ships only `deny` rules, so what runs unasked depends on the owner's settings and permission mode; `hooks/auto-approve-allowed-commands.sh` can only allow, and stays silent on substitutions, redirects to a file, loops, and shells and wrappers such as `bash`, `env` or `xargs`.
- **Claude Code's own prompt for a file-tool write under `.claude/`**, which an allow rule does not stop (`scripts/build-loop.sh`, the comment on `--worktree-base`).
- **Any other tool that needs approval** in the owner's mode, such as a web fetch or a connector.

These cannot hang one: `hooks/live-verify-gate.sh` and `hooks/claude-config-audit.sh` answer with an exit code, and the logging and reminder hooks give no permission decision.

## Results

- The new test file passes, and so do the guard's and the marker's existing ones, unchanged.
- **Live run** (`runs/guard-subagent-deny-2026-12-23/`): the real Claude Code 2.1.357 against a fake API, so no model and no quota. A background subagent and the main thread each send the same command. With the old guard both prompt. With the new one the subagent gets the refusal text and its next call runs; the main thread still prompts. Both callers report the same `session_id`.
- **Replay** (`replay.py.txt` and `results/replay.txt` beside the live run): without `agent_id`, the calls up to the brief's time give the table under "Measured" again. With it, no Bash call of the session asks, and the two Write asks stay.

## Review state

The first dispatch finished no review pass. Its one reviewer returned nothing in 30 minutes and was stopped. That loop recorded that the reviewer was not waiting on an approval. The dev cycle checked and found that it was: it had sent two commands together, one came back, and the other gets `ask` when replayed through the guard (Q-506, the question that sent this branch back).

The second dispatch merged main (this branch's failure-pattern entry became FP-217, and is FP-219 since the third dispatch) and started the review loop from its first pass. `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md` has the passes. The first one changed the refusal's text: it states the rule, limits the script route to reading, and no longer lists the session's fetches, since those URLs and queries can carry web text to an agent that fetched nothing. The second said where a scratch file may go. The third, the confirming pass, found nothing wrong with the change; its fixes are to documents, one test's name and one script's header, and no reviewer has read those.

The third dispatch only merged main again, because the network proxy fix had landed with FP-217 and FP-218. Both conflicts were in records (`docs/failure-patterns.md` and `docs/reviews/override-log.md`) and keep both sides; this branch's entry is now FP-219. The guard, its tests and the guides' text on it are as the third pass left them, so no further review pass ran (the send-back rule in `workflows/review-fix-loop.md`).

One point from the stopped reviewer's files: a few reads are refused even alone (`cat` of a skill under `/home/node` with a later ` -c`, a `grep` for `->`), so splitting does not free them. The refusal's other route, the Read tool, does.

## Files read

Last verified: 2026-12-23
hooks/guard-trusted-writes.py
hooks/web-taint-mark.py
hooks/wiring.json
hooks/auto-approve-allowed-commands.sh
hooks/live-verify-gate.sh
test/hooks/guard-trusted-writes.bats
guides/bare-host-hook-wiring.md
guides/cc-isolated-usage.md
guides/sandbox-tool-map.md
README.md
scripts/build-loop.sh
runs/edit-deny-probe-2026-12-15/harness/
runs/guard-taint-check-2026-12-15/
docs/working/research-2026-11-19-guard-worktree-taint.md
docs/failure-patterns.md

## For the dev cycle

- **After the next release:** replay that session's subagent calls through the image's guard, with each call's `agent_id` set. Expect no Bash `ask`. The script sets `agent_id` itself, so this checks the image's guard only. That Claude Code still sends the field shows in the new sessions' own transcripts: look for the refusal's text ("you are a subagent, whose prompt can wait unseen") among the tool results, or repeat the live run. Then look for an agent that stopped after a refusal. The script is `runs/guard-subagent-deny-2026-12-23/replay.py.txt`; its header has the usage. For the "more than 50 a session" trigger, run it with `--no-agent-id` and read the Bash `ask` rows.
- **Skill-editing briefs still need a session that has fetched nothing.** This branch does not lift that hold: their Edit calls ask as before.
- **To file: a gap in the guard, older than this branch.** In a session that has fetched web content, `echo x >CLAUDE.md`, `>>AGENTS.md` and `>CLAUDE.local.md` get no opinion, because `SOFT_FRAG` (`hooks/guard-trusted-writes.py`) wants a space, quote, `=` or `/` before a bare name. The security review tried adding `>`, `|` and `&` to that set in a scratch copy: all six spellings it knew were then stopped. It narrows, so it needs no owner decision, only its own unit with pinned cases and a live run. The header's Bash SOFT paragraph should name the limit in the same commit.
- **Q-515** (whether the guard should let scratch files pass without asking) is about the Edit and Write asks this branch leaves. Refusing those in a subagent, as this branch does for shell commands, is an option it does not list. If its answer changes what a Write asks about, five texts repeat that rule: the refusal and the header in the guard, `guides/sandbox-tool-map.md`, `guides/bare-host-hook-wiring.md` and `guides/cc-isolated-usage.md`.
- **Idea, not built:** `WRITE_PRIMITIVE` reads `/home/node/... -c` as `node -c`, so a `head -c` after such a path on the same line counts as a write. Four of the 23 asks came from it. The same pattern feeds the hard rules, so a fix loosens them and needs its own unit. That unit should also bound the scan: on one 128 KiB line of repeated `python ` it took 12 seconds, on main too.
- **Idea, not built:** `SOFT_FRAG` names `.claude/skills` only, so a shell write to `skills/x/SKILL.md` in a checkout gets no opinion while an Edit of the same file asks.
- **The roadmap's idea to name an agent that has waited over ten minutes on one call** still has a use: the other prompts listed above remain.
