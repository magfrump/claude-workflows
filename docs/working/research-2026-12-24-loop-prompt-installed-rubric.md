# Research: the build loop reads the installed rubric reference

- **Goal**: A build loop takes the rules that judge its own work, and the drift check's script, from the installed copy, never from the branch it is building.
- **Problem framing**: Three texts (the prompt, `pr-prep.md`, `review-fix-loop.md`) hand a loop its branch's copy of a file that judges it. Considered and discarded: "a loop only consults these files for a format" (`rubric.md` sets severity and the words that close a row).
- **Project state**: this branch delivers the wording and its pins · follows the merge at 20fe7a97, which did the same for review agents · not blocked (cite: docs/working/research-2026-12-23-review-briefs-installed-skills.md)
- **Task status**: complete

## What exists

- `loop_prompt` in `scripts/build-loop.sh` prints the loop's prompt. Its line "Each review pass of that loop" named `skills/code-review/references/rubric.md`, a relative path, and the prompt tells the loop to start every command in its worktree. [observed]
- `workflows/pr-prep.md` step 3c called the checkout's `scripts/lite-review.py` "the same file" as the installed one in claude-workflows, and `workflows/review-fix-loop.md` named the checkout's script there. On a branch that edits the script they differ. [observed]
- `skills/code-review/SKILL.md`, "Which copy an agent follows", has the rule for skill files and the line a run writes when a file is not the installed one. The rubric format mentions that line; the chat format did not. [observed]
- `~/.claude/skills`, `scripts` and `workflows` link into `/opt/claude-workflows`, the image payload. [observed]

## How often it happened

Counted with the script under "For the dev cycle", over 30 days of build-loop transcripts in this container (a transcript counts when its first message starts a loop):

| What | Transcripts that used a checkout's copy | Transcripts that used the installed copy |
|---|---|---|
| Read `rubric.md` | 76 | 65 |
| Ran the drift check | 60 | 11 |

One transcript can be in both columns, and one of the 60 only quotes the command. A read is not proof that the loop followed that copy: a loop that changes `rubric.md` reads it as its own work. [observed, with that limit]

In the same 30 days, 6 of the 125 build-loop merges changed `rubric.md` and 5 changed `lite-review.py`. Those are the branches where the two copies differ because of the loop's own work. [observed]

## Invariants

- The prompt's review line stays one line, directly under the line that names the review-fix loop (`test/scripts/build-loop-dispatch.bats`). [observed]
- Every one-line `lite-review.py --…` call names `--mode fix-drift` (`test/lite-review-fix-drift-prompt.bats`). [observed]
- The new `Fix-commit drift check:` line goes under the rubric's Scope line, where the `Skill file:` line goes. `scripts/lib/rubric-check.sh` reads the whole rubric, but no pattern in it matches this line, so the rows and the runs count it reads stay the same. [observed]

## Prior art

The merge at 20fe7a97: agents follow the installed skill file, and a run with no installed copy says which file it used. This change reuses that rule by name and adds no second one.

## Gotchas

- Failure-pattern grep: FP-211
  - It is about rows the drift script dropped without notice: a check that did not really run must say so. The new text does that for a missing script.
- Failure-pattern skip: same cause as the draft entry in docs/working/research-2026-12-23-review-briefs-installed-skills.md (a review text that names the branch's copy of a rules file); one entry should cover both.
- The installed copy can be older than main. A loop then follows the last release's rules, which is what constraint H1 (a change cannot edit the code that reviews it, `docs/constraints.md`) asks for. This run met that: its installed `rubric.md` lacked the `Skill file:` paragraph that main has.
- The gate prints the prompt from the copy of `build-loop.sh` the cycle runs, so the new line reaches loops when that copy has it.

## Choices

- **Which path the prompt names:** `~/.claude/skills/…`, the form the workflows use for installed files. Some skills write the same folder as `$HOME/.claude/skills/…`. `/opt/claude-workflows/…` exists only in the container. A `git show` of main's copy works only in this repo. One viable option.
- **No installed rubric reference:** the prompt points to the skill's "No installed copy" rule and asks for its line. It does not repeat the order of fallbacks.
- **No installed `lite-review.py`:** go on to the full pass and write that in the rubric. The same holds when the script fails or reports an empty diff. Constraint H2 (gates fail closed and say what was not enforced) says a cost-saving pre-step falls through to the full step. Running the checkout's script instead would bring back the fault.
- **Testing a change to the script:** also run the checkout's script and record that run as a test. The installed run stays the check.

## The router skills (not changed)

Nine router skills, `pr-prep` among them, say to read the installed workflow "or this repo's own file when working inside claude-workflows". So a loop here may follow its branch's `workflows/pr-prep.md` and `workflows/review-fix-loop.md`. In 30 days, 9 of 125 build-loop merges changed one of those two. The prompt's `handoff: ready` line also names `workflows/review-fix-loop.md` by a relative path; it was left alone because it belongs to this choice.

| Answer | What it costs |
|---|---|
| Loops follow the installed workflows | A workflow change gets no use until the next release. After a merge, loops follow the old text until then. The nine routers, the prompt's ready line and their tests change. |
| Leave it | A branch can loosen its own review steps or exit conditions and follow them. The gate and the owner's review still judge the result, but nothing says which text the loop followed. |

**Is it the owner's to make?** For build loops, no: constraint H1 already answers it (installed), and the cost is a delay of one release. It needs its own brief, because it touches nine skills. For a person's own session in this repo, yes: trying an unreleased workflow there is a preference, and the same router text serves both.

## Plan

1. Name the installed file in the prompt, with the rule and the no-copy case. Pin it on `--start` and `--prompt`.
2. Point both workflows at the installed script; put the test route and the missing-script case in `review-fix-loop.md` only.
3. Add the `Skill file:` line's place to `chat-synthesis.md`, and the drift-check line's place to `rubric.md`.
4. Review, then close the brief.

Failure modes considered: the relative path comes back (the prompt test refuses a `skills/NAME/…` path that is not under `~/.claude/`; it does not see `skills/NAME` with no slash after it, or `skills//…`); a workflow offers the checkout's script again (the drift-check test refuses the old wording and any change to the sentences it pins, which leave out only the paragraph's last clause; it does not catch every new way to say it); the missing-copy case goes quiet (all three tests). **Rollback:** `git revert` of the merge, then a release.

**Checked:** with the prompt, either workflow or the chat format put back to its old text, a test fails. Single changes that each fail at least one test: in the prompt, the relative path, no "never from a copy in your worktree", no "never use another copy without that line", an added `./skills/…` path and an added worktree path; in `review-fix-loop.md`, no "in claude-workflows too", "can replace the installed run", and a missing or failed script only noted; one weaker wording each in `pr-prep.md`, `chat-synthesis.md` and `rubric.md`. [observed]

No guide needs a matching line: none names the drift check's script as a step. `guides/cc-isolated-usage.md` mentions `scripts/lite-review.py` only for how it calls `claude`.

## Files read

Last verified: 2026-12-24
- scripts/build-loop.sh
- scripts/lite-review.py
- scripts/lib/rubric-check.sh
- workflows/pr-prep.md
- workflows/review-fix-loop.md
- workflows/research-plan-implement.md
- skills/code-review/
- skills/pr-prep/SKILL.md
- test/scripts/build-loop-dispatch.bats
- test/skills/review-fix-discipline.bats
- test/skills/subagent-context-delivery.bats
- test/lite-review-fix-drift-prompt.bats
- hooks/live-verify-gate.sh
- docs/constraints.md
- docs/failure-patterns.md
- docs/working/research-2026-12-23-review-briefs-installed-skills.md

## For the dev cycle

**Check a month after the release that carries this change**, in the container. The script prints the counts, then one line for each transcript that used a checkout's copy: when it started, what it used, and its path. Before the change: rubric 76 checkout and 65 installed, drift check 60 checkout and 11 installed.

```bash
python3 - <<'PY'
import collections, glob, json, os, re, time
DAYS = 30  # or the days since the release, if fewer
P = r"[^\s'\"`;|&()<>]*"
SHELL = {"rubric": re.compile(r"\b(?:cat|sed -n|head|tail|awk)\b[^|;&\n]*?(%sskills/code-review/references/rubric\.md)" % P),
         "drift check": re.compile(r"(%sscripts/lite-review\.py)\s+--repo" % P)}
def kind(p):
    return "installed" if re.search(r"\.claude/(skills|scripts)/|/opt/claude-workflows/", p) else "checkout"
seen, loops = set(), {}
for f in glob.glob(os.path.expanduser("~/.claude/projects/**/*.jsonl"), recursive=True):
    if os.path.getmtime(f) < time.time() - DAYS * 86400:
        continue
    text = open(f, errors="replace").read()
    first = next((l for l in text.splitlines() if '"type":"user"' in l), "")
    if not re.search(r"You are (?:the build loop for docs/working/briefs/|a build loop\b)", first):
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
            p = b["input"].get("file_path", "")
            if b["name"] == "Read" and p.endswith("skills/code-review/references/rubric.md"):
                did.add(("rubric", kind(p)))
            for what, pat in SHELL.items() if b["name"] == "Bash" else ():
                did.update((what, kind(p)) for p in pat.findall(b["input"].get("command", "")))
    if did:
        loops[f] = (re.search(r'"timestamp":"([^"]+)', text).group(1)[:16], sorted(did))
print(collections.Counter(d for _, did in loops.values() for d in did))
for f, (start, did) in sorted(loops.items(), key=lambda x: x[1][0]):
    if any(k == "checkout" for _, k in did):
        print(start, did, f)
PY
```

- **Read it so:** look only at transcripts that started after the release. A loop whose brief changes `rubric.md` or `lite-review.py` reads or tests the checkout's copy as its own work, and a `Skill file:` line in its rubric explains a fallback.
- **It worked** if every other loop used the installed copy, and any loop that ran the checkout's drift script also ran the installed one.
- **It was a mistake** if loops apply an old rule that main had already changed and a review pass or the owner has to send the work back for it, or if rubrics start to carry `Fix-commit drift check: not done` in the container for a missing script, where the script is installed.
- **To file, if wanted:**
  - the router choice above, for build loops only, together with the prompt's ready line;
  - `scripts/lite-review.py` runs `git diff` without `--text --no-ext-diff --no-textconv`, so a branch's `.gitattributes` could hide a file from the check. Today's attributes hide nothing. Worth adding when that script is next opened.
