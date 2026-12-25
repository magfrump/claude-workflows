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
[ -d /opt/claude-workflows ] || { echo "STOP: this is not the container"; exit 1; }
[ -z "${CLAUDE_CODE_SUBPROCESS_ENV_SCRUB:-}" ] || { echo "STOP: CLAUDE_CODE_SUBPROCESS_ENV_SCRUB is set, which forces default mode"; exit 1; }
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
- **2026-12-25, first run, sent back in session:** `RESULT: NOTHING LEARNED: the session was not in auto`. It decides nothing about the guard. The script prints this both when the session started in another mode and when no session started at all; the line just above it, `version and mode:`, tells which (`[]` means none started). That line was not sent back, so the cause is not known. One more run is fair, sending back both lines; after that, leave it.
- **2026-12-25, second run, sent back in session:** the same `RESULT:` line, now with its cause. Claude Code printed `Permission mode forced to default — CLAUDE_CODE_SUBPROCESS_ENV_SCRUB is set`, and `version and mode:` read `[('2.1.354', 'default')]`. The container has 2.1.358 and a session's shell there does not have that variable, so the run used another install, probably the host's. It says nothing about `auto`. In `default` the hook asked for both files and neither was written (`safetyCheck` refused the skill, `hook` refused `CLAUDE.md`), as the study found. The script now stops at once outside the container or with the variable set, so one run inside the container is still worth making.

