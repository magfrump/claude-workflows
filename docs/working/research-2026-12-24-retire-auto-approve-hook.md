# Research and plan: retire the auto-approve hook

- **Goal**: The auto-approve hook is gone: its script, its tests, its wiring, and every text that says it is there.
- **Problem framing**: A hook that approves nothing Claude Code would not already run still costs time on every shell command and upkeep on every release. Considered and discarded: "make the hook approve more" (the owner was offered that as Q-475 [2] and did not choose it).
- **Project state**: removes one hook and the image layer only it used · standalone · not blocked (cite: docs/working/briefs/2026-12-24-retire-auto-approve-hook.md)
- **Task status**: complete

Evidence for the decision itself is in `docs/working/research-2026-12-23-auto-approve-widening.md`, sections 2 to 4, and is not repeated here. Files named without a path are in `runs/retire-auto-approve-hook-2026-12-24/`.

## What exists

- `hooks/auto-approve-allowed-commands.sh` (1,073 lines) and `test/auto-approve-allowed-commands.bats` (759). The hook answers `allow` or nothing, never `ask` or `deny`, and never exits 2 on input Claude Code sends (its header, ROLE). [observed]
- `hooks/wiring.json` wires it in the `PreToolUse` group for `Bash`, beside `live-verify-gate.sh`. [observed]
- `devcontainer-config/link-claude-home.sh` merges that file into the settings at every container start, through `hooks/lib/wiring-merge.jq`. For each event the wiring carries, the merge drops every hook group whose commands all sit under the config dir's `hooks/`, then adds the current ones. So the old entry leaves with no hand edit. [observed: bats case]
- `shfmt` had one user, this hook. A search of the whole tree for the name found only the hook, its README entry, the Dockerfile, decision records, and old records and run data. So its layer goes. [observed: `rg -l --hidden -i shfmt`]

## Invariants

- The write guard, the commit gate and every deny rule are unchanged; `hooks/guard-trusted-writes.py` is not touched. Its one comment that says "any auto-approve hook's allow" speaks of any such hook, so it stays true. [observed]
- A user's own hook group survives the merge. [observed: bats case]
- No command starts running because the hook is gone (next section). [observed for the corpus; follows from "allow or nothing" for the rest]

## Does anything start running?

By design it cannot: the hook could only turn a prompt into a run. Checked two ways:

**The corpus, live.** The hook's own test file was recorded, as in the 2.1.354 re-run, and every command (all but 15 records with no command, or with settings a test broke on purpose) issued twice to the real `claude` 2.1.358 in its default mode: once with the hook wired, once without. A fake API and a stub shell, so no model and nothing under test ran (`rerun.out.txt`; the test file has grown, so 223 distinct calls where the earlier runs had 168). [observed]

| With the hook | Without it | Calls |
|---|---|---|
| Denied | Denied | 6 |
| Asks | Asks | 128 |
| Runs | Runs | 71 |
| Runs | **Asks** | 16 |
| Asks or denied | **Runs** | **0** |
| Not issued | Not issued | 2 (their rule set removes the Bash tool) |

`rerun.out.txt` lists the 16. They include `cd /tmp; ls`, `cd sub && mv a b`, `cat $HOME/x`, `echo $'a\tb\n'`, `ls 1>&-` and a heredoc holding `$HOME`. The corpus samples what asks; it gives no rule for it. The review's live probes on the same version found two more that ask although every part is allowed: `ls /tmp` and `cd sub && git log`.

**The stored verdicts of the 2.1.354 re-run** (`runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv`): each probe with the real hook against its twin with none, 129 pairs over seven probes. 53 go from running to asking, 0 the other way. That run used the hook from before its narrowing. [observed]

## What changes for a session outside `auto` mode

Where a project's rules allow the parts, commands like those above ask again, `cd DIR && git log` among them if the project allows `cd` and `git`. With this project's own rules, the hook saved no prompt in 600 real commands (the 2026-12-23 research, section 3). In `auto` mode the 8 commands the hook approved in 30 days run without it. The guide (`guides/bare-host-hook-wiring.md`, last section) says the same.

## Design choices (one line each; none had 3 viable options)

- `shfmt`: removed, not kept "in case"; a revert restores it with the hook.
- The wiring test that used the hook as its example now uses the `UserPromptSubmit` group, the one group left with two hooks, because the check needs a group that gained a hook.
- `hooks/wiring.json`'s comment also said that an edited hook entry is stranded in merged settings. That has been false since FP-161's fix (the merge matches our hook groups by where they live), and this removal depends on it being false, so it is corrected here.
- That comment and one test comment said `Read()` rules do not cover Bash. They cover some shell reads (the re-test's P5), so both now say "not every shell read".
- The merge program is not changed to pull one hook out of a group the user has added to. That group is theirs by its own rule; the result is an error line, or today's behaviour going on, not a loosened check (pre-mortem, rows 3 and 8).

## Pre-mortem: how the removal could have loosened something

It shipped, and something was less protected than before. How:

| Family | What would have happened | Why not, or what is left |
|---|---|---|
| 1. A deny lived in the hook | A command the hook refused now runs | It never refused; it only stayed silent. Corpus: 0 calls |
| 2. The commit gate shared its group | Removing the entry unwires `live-verify-gate.sh` too | A bats case asserts that the gate and the guard are each wired exactly once after the merge |
| 3. The entry stays behind, pointing at a missing file | `bash MISSING` exits 127. Claude Code treats that as a non-blocking error: an error line on each shell command, no approval, no block | Happens where the user put their own hook into our group, or the merge did not run (`CC_SKIP_HOOK_WIRING=1`, no `jq`, unparseable settings, a hand merge), or the entry spells the path another way (`$HOME/...`). The guide says so |
| 4. The credentials rule went with it | The login file becomes readable by a shell command that names it | The rule stays in `hooks/wiring.json`; its bats case stays |
| 5. More prompts push someone to a wider mode or broader rules | A person tired of prompts allows more than the hook did | Real, and outside this change. The decision-log row names the sign that would bring the hook back |
| 6. The Dockerfile edit breaks the build or drops a check | The image does not build, or another download loses its hash check | The cut is one whole layer; nothing below uses its variables; elan's hash check is untouched. The image was not built here |
| 7. A later plugin or hook that says `allow` goes unnoticed | An approval nobody reviewed | Not new: this hook never prevented it |
| 8. The entry and the old file both stay | The hook goes on approving, with nobody maintaining it | Only for an entry under a former config dir, which the merge takes for the user's own; or a bare host where `install.sh` was not rerun. Today's behaviour, not a new permission. In the new image a leftover copy finds no `shfmt` and gives no answer. The guide says to delete the entry |
| 9. The way back | A revert months from now restores a copy of an old Claude Code's rule matching, and it approves what the new one would ask about | Decision-log row 97 asks for its tests and trust probes first |

## Prior art

- The 2026-12-22 narrowing and the 2.1.354 re-run, whose harness this reuses.

## Gotchas

- Failure-pattern grep: FP-016, FP-161, FP-214 (see Prior failures section)
- Failure-pattern skip: fixes on this branch correct this branch's own prose and tests, with no reusable cause.
- The corpus lived in the deleted test file. To run `rerun.sh.txt` again, give it a checkout of 105c7dc8 and the harness from the 2026-12-15 re-test's appendices, extracted into `h/` and `c/` beside it with `runs/probe-rerun-2-1-354-2026-12-22/tools/extract.py.txt`.

### Prior failures

Command: `grep -inE 'auto-approve|shfmt|wiring|permission|dockerfile|allow.?rule' docs/failure-patterns.md`
- FP-016: a test made a live model call. Every probe here used the fake API.
- FP-161: the wiring merge left an old group beside its new version. Its fix is what makes this removal reach old settings.
- FP-214: a guard hook that failed let a write through. Here the removed hook's failure path only ever withheld an approval.

## Plan (as carried out)

1. Wiring entry and comment. 2. Hook and test file deleted. 3. Wiring tests. 4. `shfmt` layer and the elan comment that leaned on it. 5. README and guide. 6. Decision log row 97, decision 023 amendment C. Order: `[1, 2] → 3`, then `[4, 5, 6]` in any order. Size: about 190 changed code lines, plus the 1,832 deleted with the two files.

**Size cap.** The unit is far over the 400-line cap on a review unit (`workflows/pr-prep.md`, step 1a). It cannot be split under it: the two deleted files alone are 1,832 lines. Only the owner can waive the cap. Q-475 [1], the option they chose, reads "The hook, its tests and its wiring go: about 1,800 lines" at the cost of "Reading one merge entry", but it does not use the word waiver. So the work went ahead as one unit on that reading, and the ready marker tells the owner.

| Test | Expected | Level |
|---|---|---|
| Settings as the last wiring merged them, plus a user's Bash hook, hook file absent | The entry is gone; the user's hook, the guard and the gate are each wired once | integration |
| A group of ours that later gained a hook | Replaced, not duplicated | integration |

With the old `hooks/wiring.json` the first case fails, as does the existing case that every wired hook exists. [observed]

## For the dev cycle

**After the release, in a container started from the new image:**

```sh
jq '[.hooks[][]?.hooks[]? | .command // "" | select(contains("auto-approve"))] | length' ~/.claude/settings.json
```

- `0` means the entry is gone. Before the release the same command prints `1`.
- `command -v shfmt` should then find nothing.
- Anything but `0`: the guide's last bullet lists why an entry can stay. Delete it by hand.
- On a bare host, `install.sh`'s review shows an `UNWIRE hook:` line.

Also:
- Watch Q-098 (whether to ship a global allow list) can close, as the roadmap item says.
- The next image build redoes every layer below the removed one. It is slower once, and it installs that day's Claude Code even though `CLAUDE_CODE_REFRESH` did not move, so a failure of the mod check there need not come from this change.
- Watch Q-492 (re-run the permission probes when Claude Code moves on) also asks for the hook's two trust probes, and three roadmap ideas build on the hook: the version re-probe script (its corpus is the deleted test file, so it must take that from 105c7dc8), "Claude Code can drop a whole settings file the hook accepts", and "The hook reads project settings from its working directory's git root". The last two can close. A fourth, "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt", contrasts the guard with the hook and rests on #39344.
- No wiring test covers a hook group that mixes a hook of ours with the user's: with `all` changed to `any` in `hooks/lib/wiring-merge.jq`, every case still passes. The merge program is right today and is not changed here; add the case with its next change.
- Decision-log row 53 (the hook's accepted gaps, retired by row 97) still says "Revisit if", so the digest prints it each cycle. Earlier rows are out of this unit's scope; the cycle can close that trigger.
- `hooks/guard-trusted-writes.py`, `test/hooks/guard-trusted-writes.bats` and one comment in `test/link-claude-home-wiring.bats` still state issue #39344 ("a hook ask overrides a deny") as fact, which the re-tests did not find. `hooks/wiring.json` is corrected here. The rest needs an item of its own once the build that is changing the guard has merged: that build does not plan it.

## Files read

Last verified: 2026-12-24
hooks/auto-approve-allowed-commands.sh (at 105c7dc8)
hooks/wiring.json
hooks/lib/wiring-merge.jq
hooks/live-verify-gate.sh
hooks/guard-trusted-writes.py
devcontainer-config/link-claude-home.sh
devcontainer-config/install.sh
devcontainer-config/Dockerfile
test/link-claude-home-wiring.bats
guides/bare-host-hook-wiring.md
README.md
docs/decisions/log.md
docs/decisions/023-wire-hooks-from-the-image.md
docs/working/research-2026-12-23-auto-approve-widening.md
docs/working/research-2026-12-22-auto-approve-narrowing.md
docs/working/research-2026-12-15-permission-premises-retest.md
runs/probe-rerun-2-1-354-2026-12-22/
