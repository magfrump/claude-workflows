# Research: a build loop follows the installed workflow files

- **Goal**: A build loop follows the installed workflow files, never its branch's copies, and a person's own session in this repo keeps its choice.
- **Problem framing**: The loop's prompt and nine router skills let a branch supply the steps it is built and reviewed by. Considered and discarded: "loops lack the workflow files, so they read the checkout's" (the installed copies are there; loops read them too, less often).
- **Project state**: this branch delivers the wording, its pins and one failure-pattern entry · third unit after the review skills (20fe7a97) and the review rules (528c71bc) · not blocked (cite: docs/working/research-2026-12-24-loop-prompt-installed-rubric.md)
- **Task status**: complete

## What exists

- `loop_prompt` in `scripts/build-loop.sh` prints the loop's prompt. It sends a loop to `research-plan-implement`, `pr-prep` and divergent design by name, and its `handoff: ready` line named `workflows/review-fix-loop.md` by a relative path. The prompt has a loop start every command in its worktree, so that path was the branch's file. [observed]
- Nine router skills each said to read `~/.claude/workflows/NAME.md`, "or this repo's own file when working inside claude-workflows". `review-fix-loop` has no router: `pr-prep.md` links it. [observed]
- Workflow files link each other, and skill, guide and pattern files, by relative path. From an installed file those links lead to installed files. [observed]
- `skills/code-review/SKILL.md`, "Which copy an agent follows", has the "No installed copy" rule for skill files: which other copy to take, and the `Skill file:` line that says so. In claude-workflows it can end at the checkout's copy. [observed]

## How often it happened

Counted with the script under "For the dev cycle", over 30 days of build-loop transcripts in this container:

| Workflow file | Loops that read a checkout's copy | Loops that read the installed copy |
|---|---|---|
| `review-fix-loop.md` | 104 | 19 |
| `pr-prep.md` | 98 | 11 |
| `research-plan-implement.md` | 74 | 8 |
| `divergent-design.md` | 40 | 3 |

One loop can be in both columns, and a read is not proof that the loop followed that copy: a loop that changes a workflow reads it as its own work. [observed, with that limit]

## Invariants

- The prompt's review line stays directly under the line that names the review-fix loop (`test/scripts/build-loop-dispatch.bats`). The new line therefore goes above that pair. [observed]
- Each router names its installed path, keeps "Never follow a same-named file" on one line, and stays a stub (`test/skills/workflow-routers.bats`). [observed]
- The merge gate's checks do not change. The new `Workflow file:` line changes nothing `scripts/lib/rubric-check.sh` prints: a rubric with and without it parses the same. [observed]

## Prior art

The two earlier units. This one keeps the form of their line for a missing file, with `Workflow file:` in place of `Skill file:`, and takes a safer copy (see "Choices").

## Gotchas

- Failure-pattern grep: FP-226
  - It is the entry this branch adds, for the first unit's fault, which has the same cause as this one.
- The prompt is printed by the copy of `build-loop.sh` the cycle runs, so the new line reaches loops when that copy has it. The routers' change reaches them at the next release.
- The installed files can be older than main. A loop then follows the last release's steps, which is what constraint H1 asks for (code that reviews a change runs from a copy the change cannot edit, `docs/constraints.md`).

## Choices

- **Can the routers tell a build loop from a person's session?** Yes: the second line of a loop's prompt calls it "the build loop for" its brief. So each router's offer of the repo's own file now reads "except in a build loop", and nothing else in the routers changes. The other option was the prompt alone; it would leave a skill that contradicts the prompt.
- **Where the rule lives:** in the prompt. The routers carry only the exception.
- **Subagents:** a fresh one does not see the loop's prompt, so a router's "except in a build loop" does not reach them. The prompt has the loop tell each one the rule; the routers stay as they are.
- **A missing or unreadable installed file:** in claude-workflows the loop follows the default branch's copy, at the commit that branch had when the loop was dispatched, which the loop's branch cannot change, and says so. Anywhere else, or with no such file, it stops, because a loop without its review steps cannot be ready (constraint H2: a missing dependency refuses and says so). The other option, the "No installed copy" rule, can end at the branch's own copy and has no answer for a workflow that is nowhere.
- **Where the line goes:** the research doc, since a loop reads its first workflow before it has a rubric, and the rubric, whose format names the line's place beside the two like it.

## Plan

1. Pin the prompt's new line and ready line, the routers' exception and the rubric format's sentence in three test files. They fail on the old text.
2. Change the prompt, the nine routers and `rubric.md`. The router change makes the five stored divergent-design eval reports stale, so regenerate them.
3. Add the drafted failure-pattern entry as FP-226.
4. Review, then close the brief.

Failure modes considered: a relative workflow path comes back in the prompt (the test refuses a bare, `./` or worktree `workflows/NAME.md`; its comment names what it does not see); a loop that changes a workflow stops editing its copy, or follows it (the "your copy is your work" sentence is pinned); a fallback goes quiet (the line is pinned); a router offers the repo's file to loops again (pinned for every router). `/pre-mortem` and `/architecture-review`: not triggered (wording in a prompt, nine stubs and one format note; no enforcement file; no code module changes). **Rollback:** `git revert` of this branch's merge commit, then a release; nothing else holds state.

No guide says which copy of a workflow a loop follows (searched `guides/`, `docs/thoughts/`, `docs/dev-cycle.md`, `README.md`, `AGENTS.md` and the global instructions), so none changes. Decision-log row 66 says each router names the installed copy, which stays true.

## Files read

Last verified: 2026-12-24
- scripts/build-loop.sh
- scripts/lib/rubric-check.sh
- skills/*/SKILL.md (the nine routers and code-review)
- skills/code-review/references/rubric.md
- workflows/pr-prep.md
- workflows/review-fix-loop.md
- workflows/research-plan-implement.md
- test/scripts/build-loop-dispatch.bats
- test/skills/workflow-routers.bats
- docs/constraints.md
- docs/failure-patterns.md
- docs/decisions/log.md
- docs/working/research-2026-12-24-loop-prompt-installed-rubric.md
- docs/working/research-2026-12-23-review-briefs-installed-skills.md

## For the dev cycle

**Check a month after the release that carries this change**, in the container. The script prints the counts, then one line for each loop that read a checkout's copy: when it started, which files, and its transcript.

```bash
python3 - <<'PY'
import collections, glob, json, os, re, time
DAYS = 30  # or the days since the release, if fewer
PATH = re.compile(r"[^\s'\"`;|&()<>]*workflows/[a-z-]+\.md")
SHOW = re.compile(r"\b(?:cat|sed -n|head|tail|awk)\b[^|;&\n]*")
def kind(p):
    return "installed" if re.search(r"\.claude/workflows/|/opt/claude-workflows/", p) else "checkout"
seen, loops = set(), {}
for f in glob.glob(os.path.expanduser("~/.claude/projects/**/*.jsonl"), recursive=True):
    if os.path.getmtime(f) < time.time() - DAYS * 86400:
        continue
    text = open(f, errors="replace").read()
    first = next((l for l in text.splitlines() if '"type":"user"' in l), "")
    if not re.search(r"You are (?:the build loop for docs/working/briefs/|a build loop\b|an autonomous build loop\b)", first):
        continue  # only a loop's own transcript, not a cycle's or a reviewer's
    did = set()
    for line in text.splitlines():
        if '"tool_use"' not in line:
            continue
        try:
            blocks = (json.loads(line).get("message") or {}).get("content")
        except ValueError:
            continue
        for b in blocks if isinstance(blocks, list) else []:
            if b.get("type") != "tool_use" or b["id"] in seen:
                continue
            seen.add(b["id"])
            if b["name"] == "Read":
                found = PATH.findall(b["input"].get("file_path", ""))
            elif b["name"] == "Bash":
                found = [p for c in SHOW.findall(b["input"].get("command", "")) for p in PATH.findall(c)]
            else:
                found = []
            did.update((os.path.basename(p), kind(p)) for p in found)
    if did:
        loops[f] = (re.search(r'"timestamp":"([^"]+)', text).group(1)[:16], sorted(did))
for (name, k), n in sorted(collections.Counter(d for _, did in loops.values() for d in did).items()):
    print(n, name, k)
for f, (start, did) in sorted(loops.items(), key=lambda x: x[1][0]):
    if any(k == "checkout" for _, k in did):
        print(start, [n for n, k in did if k == "checkout"], f)
PY
```

- **Read it so:** look only at loops that started after the release. A loop whose brief changes a workflow file reads its worktree's copy as its own work. The script sees only the Read tool and `cat`, `sed -n`, `head`, `tail` and `awk`: it does not list a fallback (`git show`) or a read with `rg`, and it counts `cd ~/.claude && cat workflows/NAME.md` as a checkout's. To find fallbacks, search the research docs and rubrics for `Workflow file:`.
- **It worked** if every other loop it lists has such a reason. The script does not count a loop's subagents.
- **It was a mistake** if loops apply an old step that main had already changed, and a review pass or the owner has to send the work back for it; if a loop briefed to change a workflow leaves its worktree's copy alone or tries to edit the installed one; or if a person's session in this repo stops being offered the repo's own file.
- **To file:** the prompt's sentence for a missing code-review skill, and that skill's "No installed copy" rule, can still end at the branch's own copy of a skill file, with a line that says so. The default branch's commit would be the safer fallback there too.
