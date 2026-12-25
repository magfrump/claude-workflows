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
| [Q-541](#q-541--merge-gate-2026-12-24-loops-follow-installed-workflows-b0971d60be08) | you: judgment | Merge the change that makes a build follow the installed workflow files, not the copies in its own branch? | 2026-12-24 |
| [Q-542](#q-542--merge-2026-12-24-guard-refuse-by-mode-a0d1c9d2a5cf) | you: judgment | Merge the change that makes the write guard refuse, in place of asking, in a permission mode where its ques... | 2026-12-24 |
| [Q-528](#q-528--image-lag) | you: terminal | Install the release that carries the nine merges you approved on 2026-12-24? | 2026-12-24 |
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

### Q-541 · merge-gate-2026-12-24-loops-follow-installed-workflows-b0971d60be08
**Needs:** you: judgment · **Opened:** 2026-12-24 · **Status:** OPEN

Merge the change that makes a build follow the installed workflow files, not the copies in its own branch?

**If you say no:** a build goes on being free to follow its own branch's workflow files, which hold the steps of its review and the rules for when that review ends. A branch could loosen them and then be reviewed by them. Nothing is known to have done so.

This is the second half of what you approved in Q-539 (a build reads the rules that judge its work from the installed copy). That one covered the rules for judging findings; this one covers the workflow steps.

**This changes the gate's own code:** `scripts/build-loop.sh`. Only the text of the prompt a build gets, and a comment, change there, not a check the gate makes.

**What an attacker would want here:** a stranger's text that reached a build, say from a web page or a dependency's README, would want the build to skip or shorten its own review. Today it could get that by having the build edit the workflow in its own branch. After this change the build is told to follow the installed copy, which a branch cannot change. The reviews and the cycle found no new way in.

**Instruction files it changes:** nine router skills (short skills that send a session to a workflow file: `branch-strategy`, `codebase-onboarding`, `divergent-design`, `parallel-worktrees`, `pr-prep`, `research-plan-implement`, `spike`, `task-decomposition`, `user-testing-workflow`), and one sentence in `skills/code-review/references/rubric.md`.

**Open points:**

- It is an instruction, not something the gate enforces. Only use will show whether builds obey it; a check a month after the release is written down.
- When no installed workflow file can be read, a build uses the default branch's copy and records that. If there is none either, it stops. The stop was the build's own choice.
- After this merge, the paste in Q-528 (the waiting release) refuses until the cycle writes a new one, which it does right after the merge.
- The build ran 99 of the 145 test files, all that read a changed file among them, and none failed. The full check runs after the merge.

- **What changes for you:** nothing. Your own session in this repo can still use the repo's own workflow files. It takes effect at the release after it merges.
- **What changes for a build:** a change to a workflow helps builds only after the next release.
- **What the cycle checked itself:** the 38 tests in the three changed test files pass, and the change to the prompt, the rules file, the tests and three of the nine skills was read; the test holds the sentence the same in all nine.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-24-loops-follow-installed-workflows.md`, 0 red and 4 amber rows, none open; the last pass read the whole branch and found no red or amber. Fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | Builds follow the released workflows | None: a new paste for Q-528 follows by itself | A workflow fix reaches builds one release later than it does now |
| **[2] drop** | Builds may follow their own branch's copy | None | A branch that edits its review steps is reviewed by its own edit |
| **[3] changes needed** | Back to its build with your note, which has to say what to change | A later merge question | The change misses the next release |

- **Read:** `git diff refs/heads/main...b0971d60 -- scripts skills`.
- **Blocks:** nothing.
- **Interim:** nothing merges.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

You are asked because the change edits gate code (`scripts/build-loop.sh`), which never merges without you.

TIP: b0971d60be08a145d4ea20b1860f6af843de36f6

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md b0971d60be08a145d4ea20b1860f6af843de36f6 492758cb6e49cc83f9e051a26877a0c0cd2edb05
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M docs/failure-patterns.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md A docs/reviews/api-consistency-review-2026-12-24-loops-follow-installed-workflows.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md A docs/reviews/code-fact-check-report-2026-12-24-loops-follow-installed-workflows.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md A docs/reviews/code-fact-check-report-r1-2026-12-24-loops-follow-installed-workflows.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md A docs/reviews/code-fact-check-report-r2-2026-12-24-loops-follow-installed-workflows.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md A docs/reviews/code-fact-check-report-r3-2026-12-24-loops-follow-installed-workflows.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md A docs/reviews/code-review-rubric-2026-12-24-loops-follow-installed-workflows.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md A docs/reviews/security-review-2026-12-24-loops-follow-installed-workflows.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md A docs/reviews/self-eval-workflow-routers.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md A docs/reviews/tech-debt-triage-review-2026-12-24-loops-follow-installed-workflows.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md A docs/working/research-2026-12-24-loops-follow-installed-workflows.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M scripts/build-loop.sh
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M skills/branch-strategy/SKILL.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M skills/code-review/references/rubric.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M skills/codebase-onboarding/SKILL.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M skills/divergent-design/SKILL.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M skills/parallel-worktrees/SKILL.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M skills/pr-prep/SKILL.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M skills/research-plan-implement/SKILL.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M skills/spike/SKILL.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M skills/task-decomposition/SKILL.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M skills/user-testing-workflow/SKILL.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/scripts/build-loop-dispatch.bats
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.stamp
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.transcript.jsonl
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.stamp
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.transcript.jsonl
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.stamp
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.transcript.jsonl
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.report.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.stamp
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.transcript.jsonl
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.report.md
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.stamp
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.transcript.jsonl
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/review-fix-discipline.bats
> path docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md M test/skills/workflow-routers.bats
> rubric docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md: clean docs/reviews/code-review-rubric-2026-12-24-loops-follow-installed-workflows.md: 0 red and 4 amber rows, none open
> rubric docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-24-loops-follow-installed-workflows.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In it, FP-226 is an entry in `docs/failure-patterns.md`, the list of faults seen here, and "ambers" are findings a review says must be addressed:

> ok docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md b0971d60be08a145d4ea20b1860f6af843de36f6
> What changed. A build loop's prompt now tells it to follow the installed copy
> of every workflow (~/.claude/workflows/NAME.md), never its worktree's, to tell
> each subagent the same, and to treat a workflow file its brief changes as work
> to edit and test. The "handoff: ready" line names the installed
> review-fix-loop.md.
>
> scripts/build-loop.sh is the merge gate's own code. Only the prompt's text and
> the comment above it change there; no check changes.
>
> Routers. A loop can be told apart from a person's session, because its prompt
> says "You are the build loop for". So the nine router skills now offer this
> repo's own workflow file "except in a build loop", and a person's session keeps
> the choice.
>
> A missing installed file. The loop follows the default branch's copy at the
> commit named in its prompt and writes a "Workflow file: ..." line in its
> research doc and rubric. With no such file, or in another project, it stops.
> The stop is my choice: the brief asked only that nothing falls back quietly.
> rubric.md has one new sentence that gives the line its place.
>
> Also: failure pattern FP-226 in docs/failure-patterns.md (the entry drafted for
> the earlier unit on reviewers' skill files; the number is free on every local
> branch), and the five stored divergent-design eval reports, generated again
> because the router edit made them stale (five live claude runs).
>
> Review. pr-prep's review-fix loop, three /code-review passes, and one self-eval
> of the routers. Pass 1 raised three ambers and pass 2 one; all are fixed. Pass 3
> read the whole branch with three fact-check runs and found no red and no amber,
> so the loop ended clean. Performance review was skipped: nothing here is in its
> field. The installed drift check refused the first round of fixes as too large
> (1450 KB, nearly all eval output); pass 2 read those fixes in full.
> Records: docs/reviews/code-review-rubric-2026-12-24-loops-follow-installed-workflows.md
>
> Tests. 96 of the 145 test files ran, the ones that read a changed file: 1484
> tests pass, none fail. They ran on the commits before the final docs-only one;
> six suites that read review records or changed skills were run again on it. Of
> the other 49 files I ran three, which pass; a fourth was stopped partway because
> the machine was heavily loaded. The full suite has not run. The health check
> without its test step, the hermeticity lint and the advisory --check pass.
> scripts/confine-tests.sh --probe exits 3: "confine-tests: NO CONFINEMENT
> PRIMITIVE AVAILABLE — refusing to run."
>
> Known and left open.
> - For the cycle to file: with no installed code-review skill, the prompt still
>   uses that skill's "No installed copy" rule, which can end at the branch's own
>   copy. The default branch's commit would be safer there too. Older than this
>   branch.
> - The prompt's list of stop conditions leaves out three stops it states
>   elsewhere. Low; fix with the next prompt change.
> - Whether loops obey the text shows only in use. The research doc's section
>   "For the dev cycle" has a check for a month after the release:
>   docs/working/research-2026-12-24-loops-follow-installed-workflows.md
>
> The first commit's message says 71 code lines; the count was 73, and is now 83.
> The change takes effect at the next release.
>
> Confidence: high
> Size: 83 code lines against main
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaE7QmzghyjfVgJq8Ex

### Q-542 · merge-2026-12-24-guard-refuse-by-mode-a0d1c9d2a5cf
**Needs:** you: judgment · **Opened:** 2026-12-24 · **Status:** OPEN

Merge the change that makes the write guard refuse, in place of asking, in a permission mode where its question can be lost?

**If you say no:** in `bypassPermissions` mode, a session that has read a web page can still write files under `.claude/`, such as a skill, although the guard asks. No session on record here uses that mode.

The write guard (`hooks/guard-trusted-writes.py`) asks you before Claude changes an instruction file, a skill, an agent file or a project's settings in a session that has read a web page. In `bypassPermissions` mode Claude Code writes some of those files although the guard asked (measured on 2.1.358). With this change the guard refuses there, in any mode it does not know, and when a call names no mode. The refusal tells Claude to leave the file, go on, and report the change to you.

**Open points:**

- In `bypassPermissions` mode you lose a question that did work there, the one for a root instruction file such as `CLAUDE.md`: that write is refused too, in a session that has read a web page. You would make it by hand, or in `default` or `acceptEdits` mode.
- If a later Claude Code release renames a mode, or stops naming it, the guard refuses such writes until its list of modes is updated. The refusal says so.
- Whether the question reaches you in `auto` mode is still unproven (Q-538, an optional check with your login). If it does not, taking `auto` and `plan` off the list is a one-line change to the guard, plus its tests and guides.
- Shell writes the guard does not recognise still land in `bypassPermissions` mode, as before.
- The marker below says the health check passes too. The build's report is more exact: it passed with its test step skipped, and the tests were run separately. The full check runs after the merge.
- No review pass read the last small wording edits; the cycle read the whole change to the guard.

- **What changes for you:** nothing in the modes you use. In `default`, `acceptEdits`, `dontAsk`, `plan` and `auto` every answer is the same as before. It takes effect at the release after it merges.
- **What the cycle checked itself:** the old and the new guard were given the same calls in eight cases of mode, with and without a web page read. Only the asks in `bypassPermissions`, in an unknown mode and with no mode became refusals. An ordinary file is never touched. The 138 tests in the two main guard test files pass.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-24-guard-refuse-by-mode.md`, 0 red and 13 amber rows, none open; fact-check runs per pass in that rubric: 1, 3 (the loop's own count, not checked). The build replayed 76,189 recorded calls in each of the five modes, and no answer differed.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | The guard refuses where its question can be lost | None in the modes you use | A renamed mode brings refusals until the list is updated |
| **[2] drop** | The guard goes on asking in every mode | None | In `bypassPermissions` mode, text planted in a web page could get a skill changed without your word |
| **[3] changes needed** | Back to its build with your note, which has to say what to change | A later merge question | The change misses the next release |

- **Read:** `git diff refs/heads/main...a0d1c9d2 -- hooks guides README.md`.
- **Blocks:** nothing.
- **Interim:** nothing merges.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

You are asked because its brief says review, and because the branch adds a pre-mortem (a list of ways the change could fail), a kind of file a build may not merge by itself.

TIP: a0d1c9d2a5cff38d19b1b548ae4f8eb1af853fbc

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-24-guard-refuse-by-mode.md a0d1c9d2a5cff38d19b1b548ae4f8eb1af853fbc 38a1d2d9f64a10cd60b0e9ef3294cf903e48f4ad
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M README.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/reviews/api-consistency-review-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/reviews/code-fact-check-report-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/reviews/code-fact-check-report-r1-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/reviews/code-fact-check-report-r2-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/reviews/code-fact-check-report-r3-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/reviews/code-fact-check-submitted-claims-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/reviews/code-review-rubric-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/reviews/performance-review-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/reviews/security-review-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/reviews/tech-debt-triage-review-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M docs/working/briefs/2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/working/plan-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/working/pre-mortem-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A docs/working/research-2026-12-24-guard-refuse-by-mode.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M guides/bare-host-hook-wiring.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M guides/cc-isolated-usage.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M guides/sandbox-tool-map.md
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M hooks/guard-trusted-writes.py
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A runs/guard-refuse-by-mode-2026-12-24/live-check.txt
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A runs/guard-refuse-by-mode-2026-12-24/replay-counts.txt
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md A test/hooks/guard-ask-modes.bats
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M test/hooks/guard-scratch-pass.bats
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M test/hooks/guard-subagent-deny.bats
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M test/hooks/guard-trusted-writes.bats
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M test/hooks/web-taint-mark.bats
> path docs/working/briefs/2026-12-24-guard-refuse-by-mode.md M test/link-claude-home-wiring.bats
> rubric docs/working/briefs/2026-12-24-guard-refuse-by-mode.md: clean docs/reviews/code-review-rubric-2026-12-24-guard-refuse-by-mode.md: 0 red and 13 amber rows, none open
> rubric docs/working/briefs/2026-12-24-guard-refuse-by-mode.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-24-guard-refuse-by-mode.md: 1, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-24-guard-refuse-by-mode.md a0d1c9d2a5cff38d19b1b548ae4f8eb1af853fbc
> The write guard (hooks/guard-trusted-writes.py) now refuses a write to an instruction
> file, skill, agent or project settings file, in a session that has read a web page,
> when Claude Code runs in a permission mode where the guard's question can be lost.
> Today that is bypassPermissions, any mode name it does not know, and a call that names
> none. The refusal says what to do instead. In default, acceptEdits, dontAsk, plan and
> auto every answer is the same as before.
>
> Checked:
> - 76,189 recorded calls through the old and new guard in each of the five modes: no
>   answer differs, reasons included. In bypassPermissions the 186 questions among them
>   become refusals.
> - Real Claude Code 2.1.358 against a fake API: in bypassPermissions the old guard let a
>   project skill and an installed skill be written by Write, Edit and Bash; the new one
>   stops all of them. Output: runs/guard-refuse-by-mode-2026-12-24/live-check.txt
> - A subagent under a parent in auto or plan sends the parent's mode, so it is asked as
>   before. The study had not been able to test this.
> - Review: two passes of /code-review, 0 red, every amber row fixed except one wrong line
>   count in a commit message, which cannot be edited. No review pass read the last small
>   wording edits; the live check and the replay were repeated on the final file.
> - Tests: all 146 test files on this branch with main at a9a6ebb9 merged in, 3,027 cases,
>   none failed; scripts/health-check.sh passes too. Suites that need generated skill
>   reports are not part of that run.
>   The confined test run is not possible here; scripts/confine-tests.sh --probe exits 3:
>   "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
>
> For the dev cycle (more in docs/working/research-2026-12-24-guard-refuse-by-mode.md):
> - Watch Q-535 (does the pass for a session's own scratch files work in the image after
>   the release?) feeds the guard a call and expects "asks" for a file elsewhere. That call
>   now has to name a permission mode, such as default. Without one the guard refuses, and
>   that is not a fault. I may not edit the watch list, so its text still lacks this.
> - Q-538 (the owner's terminal check: does the guard's question still reach them in auto
>   mode?) stays open. If the question is lost there, take auto and plan out of ASK_MODES in
>   the guard; the research doc lists the texts that follow.
> - The review suggests one small later unit: four guard test files each carry their own
>   copy of the same helpers.
>
> Still open by design: shell writes the guard does not recognise, such as one to a
> repository's own skills/ folder, still land in bypassPermissions. The full list is in
> docs/working/pre-mortem-2026-12-24-guard-refuse-by-mode.md.
>
> Confidence: high
> Notes: one choice departs from the study's wording. The refusal of a shell write to a
> settings file keeps its advice to use Edit or Write in bypassPermissions, with the
> condition that the session fetched no web content, because there the advice is right.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaE7QmzghyjfVgJq8Ex

### Q-528 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-24 · **Status:** OPEN

Install the release that carries the nine merges you approved on 2026-12-24?

**If you say no:** sessions and the cycle keep running the image built on 2026-12-23. In it, scratch files still prompt after a web fetch, a cycle can go on running with half its instructions after a long conversation is summarized, and a review can follow the copy of its rules in the branch it reviews.

**Ready to install.** You put it off on 2026-12-24, and nothing here is urgent. The full check (every test and lint in the repo) passed on `528c71bc`, the state this entry installs: 3,016 tests, no failure. It cannot build the image, so this install is the first test of that. Builds run in the container from time to time, and the probe below would end them: ask the session, or look at the roadmap's In flight list, before you run the probe.

- C (the image): `09bb6e068d22370a1af5e0b41277464e21595304`; M (main): `528c71bc9381b8551bef21535e9fcce8475812de`
- **Merged without your review:**
  - `8020f767 Merge branch 'docs/write-guard-write-detection' (build-loop self-merge)`: a study, documents only. It advises against teaching the write guard new kinds of write.
  - `f41a7d8f Merge branch 'docs/guard-ask-by-mode' (build-loop self-merge)`: a study, documents only. It found that the write guard's question is lost in `bypassPermissions` mode for files under `.claude/`.
- **What changes for you:**
  - `528c71bc` (Q-539 [1]): a build reads the rules that judge its work from the installed copy, not from its own branch.
  - `27d3f489` (Q-533 [1]): after a web fetch, files in the session's own scratch folders no longer prompt.
  - `07b3aea5` (Q-534 [1]): the auto-approve hook goes. In `auto` mode nothing should change; in other modes some one-liners such as `cd DIR && git log` ask again. This install is also the first build of the image without `shfmt`, a tool only that hook used, and it is slower once.
  - `470a7441` (Q-532 [1]): when Claude compares options for you, each one shows its main downside and what would prove it wrong.
  - `6b161953` (Q-522 [1]): after a summary, a dev cycle checks that it still has all its instructions, reads the missing part back, and stops if it cannot.
  - `490642fb` (Q-523 [1]): a change to `scripts/cc-mod-check.sh` (the check that Claude Code refuses planted plugins) now always comes to you. The paste below makes 12 checks where the last release's made 11.
  - `2f5d571a` (Q-524 [1]): in a session that has fetched a web page, `>CLAUDE.md` with no space is treated like `> CLAUDE.md`: you are asked, and a background agent is refused.
  - `9482d577` (Q-526 [1]): every text a build's review loop reads about when to stop gives the same rule.
  - `20fe7a97` (Q-527 [1]): review agents follow the installed skill files, never the copy in the branch they review.
- Routine: 33 cycle lands (records, roadmap, questions) and your commit of the answers file (810048f4).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 09bb6e068d22..528c71bc9381b8551bef21535e9fcce8475812de`
- Paths changed outside `docs/`: `CLAUDE.md`, `README.md`, `devcontainer-config/Dockerfile`, `devcontainer-config/cc-verify.sh`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `guides/sandbox-tool-map.md`, `hooks/auto-approve-allowed-commands.sh`, `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh`, `hooks/wiring.json`, `patterns/requesting-user-input.md`, `scripts/build-loop.sh`, `scripts/cc-mod-check.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `skills/draft-review/SKILL.md`, `workflows/divergent-design.md`, `workflows/parallel-worktrees.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`; under `runs/`: 11 paths; under `test/`: 28 paths; under `docs/`: 130 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/` and `hooks/`, so the install re-blesses: right after the install and before any probe or launch, send back three lines, the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the three lines above, run `cc-isolated --probe-only ~/claude-workflows; echo "exit $?"` and send back its last five lines. Expected: a line ending `refused all four planted mods (N s)`, then `Boundary self-probe and mod check passed`, `Recorded config`, and `exit 0`. It recreates this repository's container, which ends any session running in it (for watch Q-511, the first real run of the mod check at launch)
- Ask: then start `cc-isolated` on this repository, exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected) (for watch Q-496, the host check of the script that scans a checkout when a session ends)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "528c71bc9381b8551bef21535e9fcce8475812de:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 528c71bc9381b8551bef21535e9fcce8475812de: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

