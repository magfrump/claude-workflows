# Research: a build loop follows the installed workflow files

- **Goal**: A build loop follows the installed workflow files, never its branch's copies, and a person's own session in this repo keeps its choice.
- **Problem framing**: The loop's prompt and nine router skills let a branch supply the steps it is built and reviewed by. Considered and discarded: "loops lack the workflow files, so they read the checkout's" (the installed copies are there; loops read them too, less often).
- **Project state**: this branch delivers the wording, its pins and one failure-pattern entry · third unit after the review skills (20fe7a97) and the review rules (528c71bc) · not blocked (cite: docs/working/research-2026-12-24-loop-prompt-installed-rubric.md)
- **Task status**: complete

## What exists

- `loop_prompt` in `scripts/build-loop.sh` prints the loop's prompt. It sends a loop to `research-plan-implement`, `pr-prep` and divergent design by name, and its `handoff: ready` line named `workflows/review-fix-loop.md` by a relative path. The prompt has a loop start every command in its worktree, so that path is the branch's file. [observed]
- Nine router skills each say to read `~/.claude/workflows/NAME.md`, "or this repo's own file when working inside claude-workflows". `review-fix-loop` has no router: `pr-prep.md` links it. [observed]
- Workflow files link each other, and skill, guide and pattern files, by relative path. From an installed file those links lead to installed files. [observed]
- `skills/code-review/SKILL.md`, "Which copy an agent follows", has the "No installed copy" rule: which other copy to take, and the line that says so. [observed]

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
- The merge gate's checks do not change. The new `Workflow file:` line is not a table row or a `Fact-check runs:` line, the things `scripts/lib/rubric-check.sh` reads. [observed]

## Prior art

The two earlier units. This one reuses their rule for a missing file by name, with `Workflow file:` in place of `Skill file:`.

## Gotchas

- Failure-pattern grep: FP-226
  - It is the entry this branch adds, for the first unit's fault, which has the same cause as this one.
- The prompt is printed by the copy of `build-loop.sh` the cycle runs, so the new line reaches loops when that copy has it. The routers' change reaches them at the next release.
- The installed files can be older than main. A loop then follows the last release's steps, which is what constraint H1 asks for (code that reviews a change runs from a copy the change cannot edit, `docs/constraints.md`).

## Choices

- **Can the routers tell a build loop from a person's session?** Yes: a loop's prompt opens by calling it "the build loop for" its brief. So each router's offer of the repo's own file now reads "except in a build loop", and nothing else in the routers changes. The other option was the prompt alone; it would leave a skill that contradicts the prompt.
- **Where the rule lives:** in the prompt. The routers carry only the exception.
- **A missing or unreadable installed file:** the "No installed copy" rule picks the other copy, and the prompt gives the line to write, because that rule's own line speaks of skills.
- **No change to `rubric.md`:** the prompt says where the line goes.

## Plan

1. Pin the prompt's new line and ready line, and the routers' exception, in the two test files. They fail on the old text.
2. Change the prompt and the nine routers.
3. Add the drafted failure-pattern entry as FP-226.
4. Review, then close the brief.

Failure modes considered: a relative workflow path comes back in the prompt (the test refuses any `workflows/NAME.md` not under `~/.claude/`); a loop that changes a workflow stops editing its copy, or follows it (the "your copy is your work" sentence is pinned); a fallback goes quiet (the line is pinned); a router offers the repo's file to loops again (pinned for every router). `/pre-mortem` and `/architecture-review`: not triggered (wording in a prompt and nine stubs, no enforcement file, no module boundary). **Rollback:** `git revert` of this branch's merge commit, then a release; nothing else holds state.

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

- **Read it so:** look only at loops that started after the release. A loop whose brief changes a workflow file reads its worktree's copy as its own work, and a `Workflow file:` line in its rubric explains a fallback.
- **It worked** if every other loop read only installed workflow files.
- **It was a mistake** if loops apply an old step that main had already changed, and a review pass or the owner has to send the work back for it; if a loop briefed to change a workflow leaves its worktree's copy alone or tries to edit the installed one; or if a person's session in this repo stops being offered the repo's own file.
