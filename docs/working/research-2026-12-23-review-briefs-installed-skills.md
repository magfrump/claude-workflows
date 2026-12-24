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
- **The other four never loaded the skill** and read the checkout's `skills/code-review/SKILL.md` as a file. For them the skill file "this session loaded" was the worktree's. Of the ten review-dispatching loops that did not load the skill, four named the worktree's copy; of the 141 that did, nine. [observed]
- **Most loops got it right under the same text.** Of those 141, 131 named the installed copy, nine a worktree's, and one only a bare relative path. The wording allowed the wrong copy; it did not demand it. [observed]

**Likeliest cause: the wording, helped by the loop's prompt.** The recorded files do not hold a loop's reason, so this is [inferred].

1. The line that introduces the sub-skills offered "the repo's `skills/` inside claude-workflows", which describes a worktree of this repo exactly.
2. The dispatch steps asked for the skill file "this session loaded" and gave the installed path only as an example ("e.g. … when installed").
3. The build loop's prompt tells it to start every command in its worktree, so the worktree's path is the one in front of it. The prompt names no `SKILL.md`, so it is not the source by itself. It now names `skills/code-review/references/rubric.md` by a relative path (`scripts/build-loop.sh`, the review line), but only 3 of the 13 loops' prompts did.

A relative link is not the cause: the briefs name absolute worktree paths.

**Did the copy matter?** Of the 12 branches (two of the 13 loops served one branch), two changed the `code-review` skill (`fact-check-report-names` and `critic-report-names`, both `SKILL.md` and `references/rubric.md`), and no merge found changed a fact-check or critic skill file. So no branch is known to have changed a reviewer's own file while that reviewer followed it. Merges were found by brief name, and whether a branch's base was newer than the installed release was not checked. [observed, with that limit]

**Linked files.** Of 1,565 agents given an installed skill file, 11 opened the checkout's `patterns/orchestrated-review.md` with the Read tool. In the same count, 61 opened a checkout's `SKILL.md` and 3 a file under its `references/` (4 opens). Whether as instructions or as reviewed material was not checked. The rule therefore says where a skill's own files come from, and that `docs/` files are the project's: the installed copy has no `docs/`, so an agent sent there would miss, for example, `docs/reviews/hallucination-patterns.md`.

## What exists

- `skills/code-review/SKILL.md`: the introducing line, Stage 1 step 1, Stage 2 step 1, Stage 2.5 step 3 and one reminder hand over a skill file.
- `skills/draft-review/SKILL.md`: the introducing line, Stage 1 step 2, Stage 2 step 2 and one reminder.
- `~/.claude/skills` is a link to `/opt/claude-workflows/skills`, which is root-owned; `../../patterns/` resolves there too. [observed]

## Invariants

- Agents still read their skill file by path, and paste stays the exception (`test/skills/code-review-context-delivery.bats`, `test/skills/subagent-context-delivery.bats`). [observed]
- The rubric's first lines and tables keep their grammar (`scripts/lib/rubric-check.sh`). The new fallback line goes under the Scope line, not among the first lines. [observed]

## Prior art

- Decision 022 records the same fault in the retired Gate 1h: its reviewer was pointed at the branch's skill file. The fix read the installed copy and warned when it fell back to the branch's. The rule here has the same shape.
- `code-review` Step 3.5 already runs the installed override-log script, never the reviewed branch's own copy.

## Design choice: what to do with no installed copy

Three rules bear on it: H1 (what reviews a change comes from a copy the change cannot edit), H2 (a gate refuses and names the gap) and the brief's criterion 3 (a host without the installed skills still works, and the run says which file it used). Criterion 3 is why the run goes on where H1 and H2 alone would have it stop.

| Option | H1 | H2 | Works on a host without the skills |
|---|---|---|---|
| Refuse to review | yes | yes | no: pruned by criterion 3 |
| Copy the file from the target branch to a scratch folder | yes | yes | in this repo only, and not for a skill the branch adds; a second mechanism (S3) |
| **Use another copy, in a fixed order, and say so** | only by disclosure | names the gap, does not refuse | yes |

The third is chosen because criterion 3 rules out the first, and the second works only in this repo and only for skills the target branch has. The second is stronger on H1 and H2 where it works. It would have cost a second mechanism for a case that does not occur in the build container, where every skill has an installed copy. The choice has the shape of Gate 1h's old fallback, which also fell back to the branch's copy and said so, but had no order and no skip. The order is: a path the user or the session gives, the file beside the loaded skill, and in claude-workflows only the checkout's. Otherwise the critic is skipped and the gap named, so another project's own `skills/` folder never supplies a reviewer's rules by itself. Residual risk: in this repo, a new critic that a branch adds is followed as the branch wrote it if the user includes it in the review (the skill's fixed list does not run it by itself), and with no installed skills at all every reviewer may follow the checkout's file. The file beside the loaded skill can also be in the reviewed repo, when the session loaded the skill from there. In each case the rubric says so; no script reads that line.

Smaller choices, one viable answer each:
- **Where the rule sits:** one section in each skill's Dependencies block; four of the five dispatch steps link it, and the fifth (code-review Stage 2.5, submitted claims) says "installed" and follows Stage 1's steps.
- **The rubric carries a `Skill file:` line only on the fallback.** Both rubric formats mention it beside the template. A line on every run would change the template and its worked example to say the same thing nearly always. The recorded briefs already show it.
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
2. **`workflows/pr-prep.md`, the lite-check step**, says that in claude-workflows `scripts/lite-review.py` "is the same file" as the installed one. On a branch that edits that script it is not. `workflows/review-fix-loop.md` ("Fix-commit drift check") names the checkout's script for claude-workflows too.
3. **The build loop's prompt** names `skills/code-review/references/rubric.md` by a relative path (`scripts/build-loop.sh`, the line starting "Each review pass of that loop"). In a worktree that is the branch's copy, and the file also defines severity and the words that close a row. The brief keeps this script out of scope. The fix is to name the installed path.
4. **`skills/code-review/references/chat-synthesis.md`** (out of scope) does not mention the fallback line; the rule in `SKILL.md` asks for it there.
5. **Loops that read `code-review` as a file** instead of loading the skill (nine of the 151 loops that dispatched reviewers) are now told to run `/code-review` by the loop prompt. Four of the nine started with a prompt that did not say so, and those are the four that named the worktree's copy. No text here can reach a loop that reads the branch's older file.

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
2. Pin it in `test/skills/subagent-context-delivery.bats` (five cases). With the old skill text put back, all five fail, and 28 single changes of the new wording (13 in code-review, 15 in draft-review) each fail at least one. [observed]
3. Review, then close the brief.

Failure modes considered: the old offer returns (the "no review skill offers" case); a new dispatch step omits "installed" (the "every dispatch step" case, for the known steps only); the fallback goes quiet (the "no installed copy" case). **Rollback:** `git revert` of the merge, then a release.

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

## For the dev cycle

**Count again a month after the release that carries this change.** Run this in the container. It prints the counts, then one line for each transcript that named a worktree's copy: when it started, whether it had loaded `code-review`, and its path. Before the change: 1,586 installed, 126 worktree, 6 other.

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
for f in sorted(where):
    text = open(f, errors="replace").read()
    start = re.search(r'"timestamp":"([^"]+)', text)
    loaded = re.search(r'"name":"Skill","input":\{"skill":"code-review"', text)
    print(start and start.group(1)[:16], "loaded" if loaded else "not loaded", f)
PY
```

- **Read it so:** a transcript that started after the release is a miss, unless its rubric carries a `Skill file:` line or the brief only discusses the file. Ignore earlier ones: the script picks files by when they last changed.
- **`other`** holds relative paths and copies in a main checkout; it was 6, so look only if it grows.
- **It worked** if loops that loaded the skill name no worktree copy (nine of 141 did before).
- **To file, if wanted:** items 1 to 4 of the search above. Item 3 is the most direct: it points a loop at the branch's copy of a file its review follows.
- **Left open by the last review pass, all small:** the rule does not say
  - whether a path the user names wins over an installed copy (it now counts only when there is none);
  - what a run does when a required skill such as `fact-check` has no file at all (it is skipped and named, like any other);
  - that a `docs/` file which sets review rules, such as `docs/UI_LAYOUT_GUIDELINES.md`, is read as of the target branch (`docs/constraints.md` already is);
  - that an old install whose `~/.claude/skills` links into the reviewed checkout counts as not installed.
