# Research: review briefs name the installed skill files

- **Goal**: A review agent follows the installed skill files, never the copy in the branch it reviews.
- **Problem framing**: The two review skills let an orchestrator hand its reviewers either copy of a skill file, and in a worktree of this repo some picked the branch's. Considered and discarded: "loops do not have the installed skill at hand" (nine of the thirteen that named a worktree's copy had just loaded the installed one).
- **Project state**: this branch delivers the wording and its pins · third item of the write-guard study's "For the dev cycle" list · not blocked (cite: docs/working/research-2026-12-23-write-guard-write-detection.md)
- **Task status**: complete

## Why review agents were given a worktree's copy

Counted from the recorded Agent dispatches of the last 30 days in this container (2,174 dispatches; no transcript text is copied here). The first reviewer skill file a brief names was taken as the one it hands over. [observed]

| First skill file named | Briefs |
|---|---|
| Installed (`~/.claude/skills/` or `/opt/claude-workflows/skills/`) | 1,586 |
| A worktree's own | 126 |
| A bare relative path | 6 |

- **The 126 match the write-guard study's count.** They come from 13 transcripts, each a build loop. No transcript mixed the two: a loop used one copy for all its reviewers. [observed]
- **Nine of the 13 had loaded `code-review` with the Skill tool**, which told them its base directory, `/home/node/.claude/skills/code-review`. They still wrote the worktree's path. So the cause is not that the installed path was unknown. [observed]
- **The other four never loaded the skill** and read the checkout's `skills/code-review/SKILL.md` as a file. For them "the file this session loaded" was the worktree's. Of the ten review-dispatching loops that did not load the skill, four named the worktree's copy; of the 141 that did, nine. [observed]
- **Most loops got it right under the same text**, 132 of those 141. The wording allowed the wrong copy; it did not demand it. [observed]

**Likeliest cause: the wording, helped by the loop's prompt.** The recorded files do not hold a loop's reason, so this is [inferred].

1. The line that introduces the sub-skills offered "the repo's `skills/` inside claude-workflows", which describes a worktree of this repo exactly.
2. The dispatch steps asked for "the file this session loaded" and gave the installed path only as an example ("e.g. … when installed").
3. The build loop's prompt tells it to start every command in its worktree, so the worktree's path is the one in front of it. The prompt names no skill file, so it is not the source by itself.

A relative link is not the cause: the briefs name absolute worktree paths.

**Did the copy matter?** Of the 12 branches (two of the 13 loops served one branch), two changed the `code-review` skill (`fact-check-report-names` and `critic-report-names`, both `SKILL.md` and `references/rubric.md`), and no merge found changed a fact-check or critic skill file. So no branch is known to have changed a reviewer's own file while that reviewer followed it. Merges were found by brief name, and whether a branch's base was newer than the installed release was not checked. [observed, with that limit]

**Linked files.** Of 1,565 agents given an installed skill file, 11 opened the checkout's `patterns/orchestrated-review.md` with the Read tool. Whether as instructions or as reviewed material was not checked. The rule therefore says where linked files come from.

## What exists

- `skills/code-review/SKILL.md`: the introducing line, Stage 1 step 1, Stage 2 step 1, Stage 2.5 step 3 and one reminder hand over a skill file.
- `skills/draft-review/SKILL.md`: the introducing line, Stage 1 step 2, Stage 2 step 2 and one reminder.
- `~/.claude/skills` is a link to `/opt/claude-workflows/skills`, which is root-owned; `../../patterns/` resolves there too. [observed]

## Invariants

- Agents still read their skill file by path, and paste stays the exception (`test/skills/code-review-context-delivery.bats`, `test/skills/subagent-context-delivery.bats`). [observed]
- The rubric's first lines and tables keep their grammar (`scripts/lib/rubric-check.sh`). The new fallback line goes under the Scope line, not among the first lines. [observed]

## Prior art

- Decision 022 records the same fault in the retired Gate 1h: its reviewer was pointed at the branch's skill file. The fix read the installed copy and warned when it fell back to the branch's. The rule here has the same shape.
- `code-review` Step 3.5 already runs the installed override-log script, "never the reviewed branch's own copy".

## Design choice: what to do with no installed copy

Hard constraints: H2 (a gap is named, never silent) and the brief's criterion 3 (a host without the installed skills still works).

| Option | H2 | Works on a host without the skills |
|---|---|---|
| Refuse to review | yes | no: pruned |
| Copy the file from the target branch to a scratch folder | yes | yes in this repo only; elsewhere the target branch has no `skills/`; a second mechanism (S3) |
| **Use the file beside the loaded skill, else the checkout's, and say so** | yes | yes |

The third dominates (Path A). It is also Gate 1h's old behaviour. Its residual risk: a branch that adds a new critic is reviewed by that critic as the branch wrote it, and the rubric says so.

Smaller choices, one viable answer each:
- **Where the rule sits:** one section in each skill's Dependencies block; every dispatch step links it.
- **No "installed" line in the rubric on a normal run:** it would change the rubric template and its worked example for a line that is nearly always the same. The recorded briefs already show it.
- **No decision-log row:** the brief fixes the rule; the one choice left is above.

## Uses that mean the working copy on purpose

| Use | Checked | Result |
|---|---|---|
| `test/skills/generate-reports.bash` | builds `SKILL_FILE` from its own checkout and passes it as the system prompt; never reads the two changed skills' text | unaffected |
| The 23 `test/skills/*/runner.bash` files | none is for `code-review` or `draft-review`; `ai-personas-critique` takes `personas.md` from the checkout itself | unaffected |
| `/self-eval` of a changed skill | its target is a path or name found under the project's `skills/`; the rule covers what an agent follows, not what it scores | unaffected |
| A review of a changed skill | the diff and the checkout's file stay the reviewed material; the rule says so | unaffected |
| Bats suites that read `skills/*/SKILL.md` | they read the checkout | unaffected |

## Search for other text (criterion 5)

Searched `skills/`, `workflows/`, `patterns/`, `guides/` and `scripts/` for text that offers a repo copy, a loaded copy or a skill-file path. No other text sends a reviewer to a checkout's skill file, so nothing outside the two skills was changed. Larger or different, listed only:

1. **The router skills** (`pr-prep`, `research-plan-implement`, `spike`, `divergent-design` and the others) say "the installed copy at `~/.claude/workflows/…`, or this repo's own file when working inside claude-workflows". They steer the loop, not a reviewer, but `pr-prep` sets how a branch is reviewed, so a branch that edits `workflows/pr-prep.md` can follow its own version. Whether loops should follow the installed workflows is a wider change than this brief.
2. **`workflows/pr-prep.md`, the lite-check step**, says that in claude-workflows `scripts/lite-review.py` "is the same file" as the installed one. On a branch that edits that script it is not.
3. **Loops that read `code-review` as a file** instead of loading the skill (nine of the 151 loops that dispatched reviewers) are told to run `/code-review` by the loop prompt already. No text here can reach a loop that reads the branch's older file.

## Gotchas

- Failure-pattern grep: FP-066, FP-067
  - Both are about repo skills that were not registered in a session. They are why the fallback exists: "installed" can be false, and it was once false without anyone noticing.
- Failure-pattern skip: the brief keeps docs/failure-patterns.md out of scope because another build adds to it; the draft entry is below.
- The installed copy can be older than main. A reviewer then follows the last release's rules until the next release, which is what H1 asks for.

Draft entry, for whoever next edits the file (the number is to be assigned):

`- **FP-NNN** 2026-12-23 symptom:build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files cause:boundary-too-wide fix:fix-the-path ref:docs/working/research-2026-12-23-review-briefs-installed-skills.md`

## Plan

One wording change with pins, so the plan stays here.

1. Add the rule section to both skills; point the introducing line, the dispatch steps and the reminder at it.
2. Pin it in `test/skills/subagent-context-delivery.bats` (four cases). With the old skill text put back, all four fail. [observed]
3. Review, then close the brief.

Failure modes considered: the old offer returns (the "no review skill offers" case); a new dispatch step omits "installed" (the "every dispatch step" case, for the known steps only); the fallback goes quiet (the "no installed copy" case). **Rollback:** `git revert` of the merge, then a release.

## For the dev cycle

**Count again a month after the release that carries this change.** Run this in the container; it prints counts only. Before the change: 1,586 installed, 126 worktree, 6 other.

```bash
python3 - <<'PY'
import collections, glob, json, os, re, time
DAYS = 30  # or the days since the release, if fewer
names = ("code-fact-check|security-reviewer|performance-reviewer|api-consistency-reviewer|"
         "architecture-review|test-strategy|tech-debt-triage|dependency-upgrade|ui-visual-review|"
         "fact-check|cowen-critique|yglesias-critique|ai-personas-critique|code-review|draft-review|self-eval")
pat = re.compile(r"(\S*?)skills/(?:%s)/SKILL\.md" % names)
seen, count, where = set(), collections.Counter(), set()
for f in glob.glob(os.path.expanduser("~/.claude/projects/**/*.jsonl"), recursive=True):
    if os.path.getmtime(f) < time.time() - DAYS * 86400:
        continue
    for line in open(f, errors="replace"):
        if '"tool_use"' not in line:
            continue
        try:
            blocks = (json.loads(line).get("message") or {}).get("content")
        except ValueError:
            continue
        for b in blocks if isinstance(blocks, list) else []:
            if b.get("type") != "tool_use" or b.get("name") not in ("Agent", "Task") or b["id"] in seen:
                continue
            seen.add(b["id"])
            m = pat.search(b["input"].get("prompt", ""))
            if m:
                p = m.group(1)
                kind = ("installed" if p.endswith(".claude/") or "/opt/claude-workflows" in p
                        else "worktree" if ".worktrees/" in p else "other")
                count[kind] += 1
                if kind == "worktree":
                    where.add(f)
print(dict(count), "transcripts naming a worktree's copy:", len(where))
PY
```

- **Read it so:** any worktree count from a session started after the release is a miss. Open that transcript and see whether the loop loaded `code-review` or read the branch's file, and whether its rubric carries the fallback line. A few may be briefs that only discuss a skill file.
- **It worked** if loops that loaded the skill name no worktree copy (nine of 141 did before).
- **To file, if wanted:** the router skills' "this repo's own file" wording (item 1 of the search above).

## Files read

Last verified: 2026-12-23
- skills/code-review/
- skills/draft-review/SKILL.md
- skills/self-eval/SKILL.md
- skills/security-reviewer/SKILL.md
- skills/pr-prep/SKILL.md
- workflows/pr-prep.md
- workflows/review-fix-loop.md
- workflows/research-plan-implement.md
- patterns/orchestrated-review.md
- guides/sub-agent-briefing.md
- scripts/build-loop.sh
- scripts/lib/rubric-check.sh
- test/skills/generate-reports.bash
- test/skills/*/runner.bash
- test/skills/subagent-context-delivery.bats
- test/skills/code-review-context-delivery.bats
- docs/decisions/022-claude-workflows-payload-in-cc-isolated.md
- docs/failure-patterns.md
- docs/working/research-2026-12-23-write-guard-write-detection.md
