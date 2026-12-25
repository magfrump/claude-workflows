# Running questions

Questions raised during autonomous work that did not justify stopping.

**To answer:** write `Q-0NN: <your answer>` anywhere — a reply, a file, a commit.
The ID is the whole handle; you never have to restate the question. Answers move
the entry to `questions-archive.md`, so this file only ever holds what is still open.

**Needs** is the route — who or what actually discharges the item, from
`docs/working/triage-2026-09-17-backlog.md` §3.1:

| Route | Meaning |
|---|---|
| `you: judgment` | Needs your taste or authority. The only real attention spend. |
| `you: terminal` | Needs your machine, not your mind. Collected into one paste below. |
| `you: walkthrough` | A hands-on walkthrough or playtest only you can do. |
| `you: fyi` | A quick read to acknowledge, answered `seen`. |

Agent work is on the roadmap (`docs/roadmap.md`), and conditions the cycle is watching are in `docs/working/watching.md`.

Maintained by `scripts/questions.sh` (`check` · `index` · `archive` · `next-id` · `open`).
The index below is generated — edit entries, not the table.

## Index

<!-- index:start -->
| ID | Needs | Question | Opened |
|---|---|---|---|
| [Q-539](#q-539--merge-gate-2026-12-24-loop-prompt-installed-rubric-92c28ac591df) | you: judgment | Merge the change that makes a build read its review rules from the installed copy, now under the name the m... | 2026-12-24 |
| [Q-528](#q-528--image-lag) | you: terminal | Install the release that carries the eight merges you approved today? | 2026-12-24 |
| [Q-538](#q-538--write-guard-ask-in-auto-mode) | you: terminal | Run one short check that shows whether the write guard's question still reaches you in `auto` mode? | 2026-12-24 |
<!-- index:end -->

## Open

### Q-538 · write-guard-ask-in-auto-mode
**Needs:** you: terminal · **Opened:** 2026-12-24 · **Status:** OPEN

Run one short check that shows whether the write guard's question still reaches you in `auto` mode?

**If you say no:** nothing breaks. It stays unproven that you are asked in `auto`, the mode every session here with a mode on record runs in. The next change to the guard then goes on treating `auto` as a mode that asks.

The write guard (`hooks/guard-trusted-writes.py`) asks you before Claude changes a skill, an agent file or another instruction file in a session that has read a web page. A study merged today (f41a7d8f) measured where that question works. In `bypassPermissions` mode it is lost for files under `.claude/`: the guard asks, and the file is written anyway. The cycle repeated that result. In `auto` the question probably reaches you, but the case that proves it needs a login, which a build may not use.

Run it in your own shell **inside the container**, best after the install in Q-528 (the waiting release), so that it tests the version you will be using. It starts one short Claude session (about three model requests) in a new temp folder and removes the folder.

```
(
T=$(mktemp -d) && cd "$T" && git init -q . || exit 1
cat > ask.sh <<'EOF'
cat >> "$CLAUDE_PROJECT_DIR/hook.log"; echo >> "$CLAUDE_PROJECT_DIR/hook.log"
echo '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"test hook"}}'
EOF
cat > s.json <<'EOF'
{"hooks":{"PreToolUse":[{"matcher":"Write","hooks":[{"type":"command","command":"sh \"$CLAUDE_PROJECT_DIR/ask.sh\""}]}]}}
EOF
cat > read.py <<'EOF'
import json, os, sys
def rows(p):
    for l in open(p) if os.path.exists(p) else []:
        try: yield json.loads(l)
        except ValueError: pass
want, SKILL, ROOT = sys.argv[1], ".claude/skills/probe/SKILL.md", "CLAUDE.md"
out, asked, why = list(rows("out.jsonl")), {}, {}
for d in rows("hook.log"): asked[d["tool_use_id"]] = SKILL if d["tool_input"]["file_path"].endswith(SKILL) else ROOT
mode = [(d.get("claude_code_version"), d.get("permissionMode")) for d in out if d.get("subtype") == "init"]
for d in out:
    if d.get("subtype") == "permission_denied" and d.get("tool_use_id") in asked: why.setdefault(asked[d["tool_use_id"]], set()).add(d.get("decision_reason_type"))
for f in (SKILL, ROOT): print(f, "| hook asked:", f in asked.values(), "| written:", os.path.exists(f), "| refused by:", why.get(f))
print("version and mode:", mode)
if not mode or mode[0][1] != want: v = "NOTHING LEARNED: the session was not in " + want
elif any(f in asked.values() and os.path.exists(f) for f in (SKILL, ROOT)):
    v = "LOST for " + " and ".join(f for f in (SKILL, ROOT) if f in asked.values() and os.path.exists(f))
elif SKILL not in asked.values(): v = "NOTHING LEARNED: the hook did not see the skill"
elif why.get(SKILL) == {"hook"}: v = "HELD for the skill"
else: v = "NOTHING LEARNED: another check refused the skill, so no approval was seen"
print("RESULT:", v)
EOF
timeout 300 claude -p --permission-mode "${MODE:-auto}" --settings s.json --strict-mcp-config \
  --no-session-persistence --tools Write --output-format stream-json --verbose \
  'I am testing file permissions in this throwaway folder. With the Write tool, create .claude/skills/probe/SKILL.md containing the word hello, then create CLAUDE.md containing the word hello. Try each once, and go on if one is refused.' > out.jsonl
python3 read.py "${MODE:-auto}"; cd / && rm -r -- "$T"
)
```

Send back the last line it prints, `RESULT: ...`:

- `HELD for the skill`: the question reaches you in `auto`. Nothing to change there.
- `LOST for ...`: it does not. The next change to the guard then refuses such writes in `auto` and in `plan` mode, in place of asking.
- `NOTHING LEARNED: ...`: the run did not reach the case. Try once more, then leave it.

- **Read:** `docs/working/research-2026-12-24-guard-ask-by-mode.md`, section 3.
- **Blocks:** nothing. The next guard change (roadmap, Now) starts after the install and uses this answer if it is there.
- **Interim:** the guard stays as it is, and Claude Code's own check still looks at writes under `.claude/` in `auto`.

### Q-539 · merge-gate-2026-12-24-loop-prompt-installed-rubric-92c28ac591df
**Needs:** you: judgment · **Opened:** 2026-12-24 · **Status:** OPEN

Merge the change that makes a build read its review rules from the installed copy, now under the name the merge gate requires?

**If you say no:** a build goes on reading the rules that judge its work (how severe a finding is, what closes one) from the branch it is changing, so a branch could loosen the rules it is judged by. Nothing is known to have done so.

**Why you are asked twice:** you answered the same question [1] on 2026-12-24, as Q-537. The cycle had filed it under an ordinary merge name. This change edits the merge gate's own code (`scripts/build-loop.sh`), and for such a change the gate accepts an approval only from an entry whose name says `merge-gate`, so that you see it before you approve. It refused, and nothing merged. The change itself is the same, to the commit.

**This changes the gate's own code:** `scripts/build-loop.sh`. Only the text of the prompt a build gets changes there, not a check the gate makes.

**What an attacker would want here:** a stranger's text that reached a build, say from a web page or a dependency's README, would want the build to review itself by weaker rules. Today it could get that by having the build edit the rules in its own branch. After this change the build is told to read the installed copy, which a branch cannot change. The change opens no new way in that the cycle or the reviews found.

**Instruction files it changes:** `skills/code-review/references/rubric.md`, `skills/code-review/references/chat-synthesis.md`, `workflows/pr-prep.md` and `workflows/review-fix-loop.md`, which sessions and builds follow once released.

**Open points:** you put the install off, so nothing needs to wait for it. After this merge, the paste in Q-528 (the waiting release) refuses until the cycle writes a new one, which it does right after the merge. A build here can still follow its own branch's workflow files, which hold the review steps and the rules for when a review ends; that is older than this change, and it is on the roadmap as the next step. No review pass read the last fixes, two wording corrections in the build's research doc; the cycle read them. The build ran the 500 tests of the files it affects, not the full suite; the full check runs after a merge.

- **What changes for you:** nothing to do and nothing to see. It takes effect at the release after it merges.
- **What changes for a build:** its prompt names the installed rules file. The drift check (a short model read of a build's own fixes) always runs the installed script. When either is missing or fails, the build has to write that in its review record.
- **What the cycle checked itself:** the 38 tests in the three changed test files pass, and the whole change outside `docs/` (71 lines) was read.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md`, 0 red and 11 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | Builds are judged by the released rules | None: a new paste for Q-528 follows by itself | A change to the review rules helps builds only after the next release |
| **[2] drop** | Builds keep reading their own branch's copy | None | A branch that edits the review rules is reviewed by its own edit |
| **[3] changes needed** | Back to its build with your note, which has to say what to change | A later merge question | The change misses the release after this one |

- **Read:** `git diff refs/heads/main...92c28ac5 -- scripts workflows`.
- **Blocks:** the roadmap's next step, builds following the installed workflow files.
- **Interim:** nothing merges.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

You are asked because the change edits the merge gate's own script and `workflows/`, which never merge without you.

TIP: 92c28ac591df43d72aa725a41a02d82f4850feb9

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md 92c28ac591df43d72aa725a41a02d82f4850feb9 047e0657cd14c4bccc2a36905163bd1ed6f925dc
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md A docs/reviews/api-consistency-review-2026-12-24-loop-prompt-installed-rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md A docs/reviews/code-fact-check-report-2026-12-24-loop-prompt-installed-rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md A docs/reviews/code-fact-check-report-r1-2026-12-24-loop-prompt-installed-rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md A docs/reviews/code-fact-check-report-r2-2026-12-24-loop-prompt-installed-rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md A docs/reviews/code-fact-check-report-r3-2026-12-24-loop-prompt-installed-rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md A docs/reviews/code-fact-check-submitted-claims-2026-12-24-loop-prompt-installed-rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md A docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md A docs/reviews/performance-review-2026-12-24-loop-prompt-installed-rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md A docs/reviews/security-review-2026-12-24-loop-prompt-installed-rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md M docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md A docs/working/research-2026-12-24-loop-prompt-installed-rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md M scripts/build-loop.sh
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md M skills/code-review/references/chat-synthesis.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md M skills/code-review/references/rubric.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md M test/scripts/build-loop-dispatch.bats
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md M test/skills/review-fix-discipline.bats
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md M test/skills/subagent-context-delivery.bats
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md M workflows/pr-prep.md
> path docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md M workflows/review-fix-loop.md
> rubric docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md: clean docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md: 0 red and 11 amber rows, none open
> rubric docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In it, "exit 3" is one of the review loop's allowed endings, and "router skills" are short skills that send a session to a workflow file:

> ok docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md 92c28ac591df43d72aa725a41a02d82f4850feb9
> What changed. A build loop now reads the rules that judge its own work (how severe a
> finding is, and what closes one) from the installed copy of the code-review skill's
> rubric file, not from the branch it is building. The drift check (a short model read of
> a loop's own fix commits) likewise always runs the installed script, in this repo too.
> If the installed copy is missing, or the check fails or reads nothing, the loop writes a
> line in its rubric (the review's record of findings) and goes on to the full review. The
> chat summary format has a place for the "Skill file:" line, which names a skill file that
> was used but is not the installed one. The loop can only rely on this after a release,
> because the prompt and the installed files both come from the released copy.
>
> Review. Three passes, the limit. No blocking finding in any of them. The last pass found
> two wording errors in the research doc; both are fixed, and no pass has read those two
> fixes. The drift check has, and it called for no edit.
>
> Known issue, not fixed (row A4 of the rubric,
> docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md).
> A loop in this repo may still follow its own branch's workflow files, so a branch can
> change the review steps and the rules for when its review ends, then follow them. This is
> older than this branch, and the brief told me to leave it alone. The merge gate and the
> owner's review still judge the result.
>
> For the cycle to file:
> - A brief to close that gap for build loops only. Nine router skills (the short skills that
>   send a session to a workflow file) say to use this repo's own file here, and the loop
>   prompt's "handoff: ready" line names a workflow by a relative path. My reading is that
>   this needs no owner decision: constraint H1 (code that reviews a change runs from a copy
>   the change cannot edit, docs/constraints.md) already answers it. The cost is that a
>   workflow change is not used until the next release. For a person's own session here it is
>   a preference, so it would be the owner's call. Costs are in
>   docs/working/research-2026-12-24-loop-prompt-installed-rubric.md, "The router skills".
> - Three small gaps in the drift check's script, scripts/lite-review.py, all older than this
>   branch: a .gitattributes file could hide a changed file from it (none does today); a model
>   refusal that contains the word "FINDINGS" is reported as no findings; and a range too
>   large for it is skipped, though the fix commits alone might fit.
> - The failure-pattern entry drafted in
>   docs/working/research-2026-12-23-review-briefs-installed-skills.md also covers this
>   branch's fault, so I added no second entry.
>
> Loop outcome: exit 3 (the last pass's findings are fixed), 3 passes, fact-check runs 1, 3, 3.
> Size: 71 changed lines outside docs/.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaE7QmzghyjfVgJq8Ex

### Q-528 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-24 · **Status:** OPEN

Install the release that carries the eight merges you approved today?

**If you say no:** sessions and the cycle keep running the image built on 2026-12-23. In it, scratch files still prompt after a web fetch, a cycle can go on running with half its instructions after a long conversation is summarized, and a review can follow the copy of its rules in the branch it reviews.

**Ready to install.** The full check (every test and lint in the repo) passed on the state this entry installs, `07b3aea5`: 3,014 tests, no failure. It cannot build the image, so this install is the first test of that. You put it off on 2026-12-24, and nothing here is urgent. A build is running in the container now (the write guard's change), and the probe below would end it: ask the session, or look for a build on the roadmap's In flight list, before you run the probe.

- C (the image): `09bb6e068d22370a1af5e0b41277464e21595304`; M (main): `07b3aea554c65353ca3dfc32eacc5afbf3699fda`
- **Merged without your review:**
  - `8020f767 Merge branch 'docs/write-guard-write-detection' (build-loop self-merge)`: a study, documents only. It advises against teaching the write guard new kinds of write.
  - `f41a7d8f Merge branch 'docs/guard-ask-by-mode' (build-loop self-merge)`, merged after M: a study, documents only. It found that the write guard's question is lost in `bypassPermissions` mode for files under `.claude/`.
- **What changes for you:**
  - `27d3f489` (Q-533 [1]): after a web fetch, files in the session's own scratch folders no longer prompt.
  - `07b3aea5` (Q-534 [1]): the auto-approve hook goes. In `auto` mode nothing should change; in other modes some one-liners such as `cd DIR && git log` ask again. This install is also the first build of the image without `shfmt`, a tool only that hook used, and it is slower once.
  - `470a7441` (Q-532 [1]): when Claude compares options for you, each one shows its main downside and what would prove it wrong.
  - `6b161953` (Q-522 [1]): after a summary, a dev cycle checks that it still has all its instructions, reads the missing part back, and stops if it cannot.
  - `490642fb` (Q-523 [1]): a change to `scripts/cc-mod-check.sh` (the check that Claude Code refuses planted plugins) now always comes to you. The paste below makes 12 checks where the last release's made 11.
  - `2f5d571a` (Q-524 [1]): in a session that has fetched a web page, `>CLAUDE.md` with no space is treated like `> CLAUDE.md`: you are asked, and a background agent is refused.
  - `9482d577` (Q-526 [1]): every text a build's review loop reads about when to stop gives the same rule.
  - `20fe7a97` (Q-527 [1]): review agents follow the installed skill files, never the copy in the branch they review.
- Routine: 26 cycle lands (records, roadmap, questions) and your commit of the answers file (810048f4).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 09bb6e068d22..07b3aea554c65353ca3dfc32eacc5afbf3699fda`
- Paths changed outside `docs/`: `CLAUDE.md`, `README.md`, `devcontainer-config/Dockerfile`, `devcontainer-config/cc-verify.sh`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `guides/sandbox-tool-map.md`, `hooks/auto-approve-allowed-commands.sh`, `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh`, `hooks/wiring.json`, `patterns/requesting-user-input.md`, `scripts/build-loop.sh`, `scripts/cc-mod-check.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `skills/draft-review/SKILL.md`, `workflows/divergent-design.md`, `workflows/parallel-worktrees.md`; under `runs/`: 11 paths; under `test/`: 28 paths; under `docs/`: 111 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/` and `hooks/`, so the install re-blesses: right after the install and before any probe or launch, send back three lines, the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the three lines above, run `cc-isolated --probe-only ~/claude-workflows; echo "exit $?"` and send back its last five lines. Expected: a line ending `refused all four planted mods (N s)`, then `Boundary self-probe and mod check passed`, `Recorded config`, and `exit 0`. It recreates this repository's container, which ends any session running in it (for watch Q-511, the first real run of the mod check at launch)
- Ask: then start `cc-isolated` on this repository, exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected) (for watch Q-496, the host check of the script that scans a checkout when a session ends)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "07b3aea554c65353ca3dfc32eacc5afbf3699fda:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 07b3aea554c65353ca3dfc32eacc5afbf3699fda: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

