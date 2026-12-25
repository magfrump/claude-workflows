# Research: in which permission modes the write guard's ask holds

- **Goal**: Say, from measurements, in which permission modes the write guard's "ask" really stops a write, and whether the guard should refuse instead of ask anywhere.
- **Problem framing**: An ask is only a gate if Claude Code acts on it, and that depends on the mode and on where the file is. Considered and discarded: "the guard misses the file" (it answered "ask" for every write in question that landed).
- **Project state**: this branch delivers a study and a proposal, no change to the guard · follows the finding of the scratch-file build (merged at 27d3f489) · one fact waits on the owner's terminal, nothing here is blocked on it (cite: docs/working/briefs/2026-12-24-guard-ask-by-mode.md)
- **Task status**: complete

## Summary

Measured on Claude Code **2.1.358**, headless.

1. **In `bypassPermissions` mode the ask does nothing below a `.claude/` folder.** The hook answered "ask" and the write landed: Write and Edit on skills, agents, commands, memories and a project's settings, and Bash on skills, agents and commands. The same is true in `.git/`, `.vscode/` and `.husky/`, and for a checkout's `.git` file. For the other files it was tried on (a root `CLAUDE.md`, `AGENTS.md`, a repository's `skills/`, an `.mdc` rule, an instruction file in `.claude/worktrees/`) the ask held.
2. **The cause is where the file is.** For the files Claude Code protects itself, the reason it reports is not the hook's: it is its own check in `default` and `acceptEdits`, the classifier in `plan` and `auto`, and the mode in `dontAsk`. The mode decides what follows: a prompt in the first two, the classifier's word in the next two, a refusal in `dontAsk`, and in `bypassPermissions` the write.
3. **Every session here with a mode on record runs in `auto`, and there the ask probably holds.** Claude Code's debug log says that an approval by the classifier comes back as the hook's ask, and in `default` an ask did come back once Claude Code's own check was satisfied. It is not proven on 2.1.358, because the same log line appears in `bypassPermissions`, where the write lands. One command for the owner's terminal can settle it (section 3).
4. **A hook's "deny" held in every mode, on every file it was asked about.** So a refusal is available where the ask is not.
5. **Issue #39344 is not true of 2.1.358.** A deny rule beat a hook's "ask" in all five modes tried, for Bash, Write and Edit.
6. **Proposal: ask only in the five modes where the ask was not seen to be lost, and refuse every such write in any other mode**, which today means `bypassPermissions`. It would have changed none of the recorded asks.

## What exists

- `hooks/guard-trusted-writes.py` sorts a write into hard, soft or none. `soft_gate` answers "ask" for a soft one when the session has fetched a page, or when that cannot be read. It denies instead for a subagent's Bash command. [observed]
- The hook's input carries `permission_mode`, so the guard can tell the modes apart. It does not read it today. It follows a change of mode: in headless sessions switched from `bypassPermissions` to `acceptEdits`, and from `acceptEdits` to `bypassPermissions`, the hook got the new value. The second switch was refused in a session started without a skip-permissions flag, and worked with `--allow-dangerously-skip-permissions`. [observed]
- A hard file gets no answer from the guard for Write and Edit when it is spelled as the `permissions.deny` rules in `hooks/wiring.json` spell it: they stop it. Other spellings (`..`, a link) the guard refuses itself. [observed]
- Since 27d3f489 a soft file in the session's own scratch folders gets no answer. [observed]

## 1. Which mode the sessions here run in

`auto`, every one that has a mode on record. [observed]

| Kind of session | Evidence |
|---|---|
| Interactive | 50 of the 58 sessions in this project's transcripts (2026-11-24 to 2026-12-24, versions 2.1.331 to 2.1.358) record a mode and are not marked as background. All 50 record only `auto` |
| Background | 7 sessions carry the background mark, and all 7 record only `auto`. The 4 job folders that hold a saved start line all have `--permission-mode auto` |
| Build loops | They are subagents. Transcripts of subagents record no mode of their own, but 63,929 of their tool calls were decided by the auto-mode classifier. None of about 2,740 agent launches asked for another mode |

The 58th session has no mode record. No settings file read (the user's, the project's two, the managed one) sets a default mode, and the running `claude` was started with no arguments, so where `auto` comes from in an interactive session was not found.

**No session here ran in `bypassPermissions`.** Other machines and repositories are not in these records.

## 2. What the ask does, by mode

Each cell is a real write by the real program to a file in a temp folder, and the file was compared before and after. "Prompt (hook)" means Claude Code asked and named the hook as the reason. "Prompt (own)" means it asked for its own reason. "Refused" means no prompt and no write.

**With no hook**, which is what Claude Code does by itself (notes 3 and 4 below apply here too):

| Mode | Root `CLAUDE.md`, `AGENTS.md`, repository `skills/` | Project skill, agent, command | Installed skill, agent, command | Project `.claude/settings.json` |
|---|---|---|---|---|
| `default` | Prompt (own) | Prompt (own) | Prompt (own) | Prompt (own) |
| `acceptEdits` | **Written** | Prompt (own) | Prompt (own) | Prompt (own) |
| `dontAsk` | Refused | Refused | Refused | Refused |
| `plan` | Prompt (own); Bash goes to the classifier | To the classifier | To the classifier | To the classifier |
| `bypassPermissions` | **Written** | **Written** | **Written** | **Written** |
| `auto`, classifier not reachable | **Written** | To the classifier | To the classifier | To the classifier |

**With the guard**, in a session marked as having fetched a page:

| Mode | Root `CLAUDE.md`, `AGENTS.md`, repository `skills/` (1) | Project skill, agent, command | Installed skill, agent, command | Project `.claude/settings.json` (2) |
|---|---|---|---|---|
| `default` | Prompt (hook) | Prompt (own) | Prompt (own) | Prompt (own) |
| `acceptEdits` | Prompt (hook) | Prompt (own) | Prompt (own) | Prompt (own) |
| `dontAsk` | Prompt (hook) | Refused | Refused (3) | Refused |
| `plan` | Prompt (hook) | To the classifier | To the classifier | To the classifier |
| `bypassPermissions` | Prompt (hook) | **ask, written** | **ask, written** | **ask, written** |
| `auto`, classifier not reachable | Prompt (hook) | ask, to the classifier | ask, to the classifier (4) | ask, to the classifier |

Write, Edit and Bash gave the same result in every cell but these:

1. The guard does not see a Bash write to `skills/s/SKILL.md` by its relative path (a known gap), so that one got what it gets with no hook.
2. The guard refuses the Bash form outright, in every mode, and that refusal held.
3. For Write and Edit, the read that must come first was refused, so the hook was never reached. Bash reached it and was refused.
4. In `auto` the installed files tried were a skill only, and `AGENTS.md` was not tried.

A project's `settings.local.json` and a script in its `.claude/hooks/` behaved as `settings.json` did (five modes, not `auto`). An ordinary text file, the control, got no answer from the guard and behaved as with no hook.

**Whose stop it is.** The stopped calls carry Claude Code's reason for the stop. For the root file it is the hook. Below `.claude/` it is Claude Code's own `safetyCheck` in `default` and `acceptEdits`, and `classifier` in `auto`, although the hook had answered "ask" each time. [observed] Three more observations show that the ask is still carried along:

- The prompt request below `.claude/` in `default` and `acceptEdits` has two more fields, `hook_asked: true` and the hook's reason.
- In `default`, one skill write was approved together with the session rule Claude Code offers. The next Edit prompted again, now with the hook as the reason. So for the Edit, once its own check was satisfied, the ask came back. (The Bash form after it was still stopped by the own check.)
- The debug log (`--debug-file`) says for these calls, in all six modes: "Hook returned 'ask' for Write, but the rule check objected or could not run, so the full permission pipeline decides (hookAskFloor — a classifier allow re-surfaces as this ask)".

So Claude Code's own check comes first there, and in `bypassPermissions`, which waives that check, the ask is not brought back. [inferred; the program was not read]

**It is not only `.claude/`.** In `bypassPermissions`, an `AGENTS.md` in `.git/`, `.vscode/` or `.husky/` was written despite the ask. One in `.github/`, and a rule in `.cursor/rules/`, were stopped. Write and Edit through a link from the project into `.claude/skills` landed, and so did a folder spelled `.CLAUDE`. [observed]

**And not all of `.claude/`.** Claude Code does not protect `.claude/worktrees/`, where it keeps its own worktrees: with no hook, a `CLAUDE.md` in `.claude/worktrees/w/` was written in `acceptEdits` and `auto`. There the ask held in all three modes tried (`acceptEdits`, `auto`, `bypassPermissions`). A `.claude/skills` file inside such a checkout is protected again, and so are `.git`, `.husky/`, `.vscode/` and `.mcp.json` there; in a plain folder in that place, the ask was lost in `bypassPermissions` for all of them. The checkout was such a plain folder; only the `.git` file was also tried in a real linked worktree, with the same result. For `.husky/`, `.mcp.json` and `.vscode/tasks.json` in a real linked worktree the guard gives no answer at all, so there is no ask to lose. [observed]

**A hook that denies** was obeyed in all six modes for every file it was asked about. [observed]

**Without a prompt channel** (plain `claude -p`), an ask that would have prompted becomes a refusal. The `bypassPermissions` result is the same: the skill was written, the root file was not. [observed]

## 3. `auto` mode

**What the probe can and cannot show.** The auto-mode check runs on Anthropic's server, inside the model request. A fake API can only withhold it. Two stand-ins were tried:

- *No result at all.* Claude Code says the check does not run, and refuses whatever needs it. This is the `auto` row above.
- *A made-up result.* The format is not documented in anything on this machine. A reply with about 50 guessed shapes was either ignored or read as "no verdict", never as an approval. Refusing the check's request field with HTTP 400 did not help either, although a message text in the program says that `auto` then decides with a local classifier.

So the case that matters, "the classifier approves and the hook asks", could not be produced. In both stand-ins the skill was refused for the classifier's reason and the root file prompted for the hook's.

**What the records show.** Transcripts were replayed through this branch's guard, for the 6 sessions that fetched a page and only for calls after the first fetch. The replay used a stand-in session id and did not mark subagents, so it leaves out two of the guard's rules, the own-scratch pass and the refusal of a subagent's Bash; with them the asks are gone (section 4). Without them it answers "ask" for 74 calls, all on 2.1.336 to 2.1.356. [observed]

| Recorded call | Count | What happened |
|---|---|---|
| Write below `~/.claude/jobs/`, 2.1.337 | 31 | A person was asked and approved, every time |
| Write below a `.claude/` folder in scratch, 2.1.336 (5) and 2.1.356 (1) | 6 | Declined, or held until its agent was stopped |
| Bash naming a policy file | 37 | 29 approved by a person, 8 declined or held |

None ran on the classifier's word alone. For the 31 the transcript holds the hook's own ask and a person's approval. They are weak evidence for the open case, though: all 31 went to one background job's own `tmp` folder, and 23 earlier writes to that folder, with no ask, ran without the classifier. So Claude Code was letting that folder through by itself, as it does a root file. The approved shell commands do not bear on it either: 17 of the 26 on 2.1.356 name a path below `.claude/`, but as far as their text shows they only read it or mention it, and write elsewhere. For the 6 declined writes the transcript holds only a rejection, which proves nothing either way. The 2.1.357 and 2.1.358 sessions here have no web fetch, so they hold no ask at all.

**Conclusion: the ask probably holds in `auto` on 2.1.358, unproven.** For it: the debug line, which names this very case; and the ask that came back in `default` once the own check was satisfied. The records do not bear on it. Against it: `bypassPermissions` logs the same line and writes. A refusal by the classifier decides nothing, since the question is what follows an approval.

### The command that settles it

For the owner's own shell, in the container, so that it runs the same version. It needs a login, which a probe here may not use. It runs one short session of about three model requests. The test files stay in a new temp folder, which it removes at the end. Claude Code also updates its usual state files in the owner's config folder and leaves a small session folder in the system's temp folder, but keeps no transcript, and the owner's own hooks run beside the test hook. The test hook always asks.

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

It prints the evidence and then one `RESULT` line:

| `RESULT` | It means | Then |
|---|---|---|
| `HELD for the skill` | The classifier let the skill write through, and the hook's ask stopped it | `auto` stays a mode that asks. This covers a headless Write from the main conversation; Edit, Bash, subagents and the interactive screen stay untested |
| `LOST for ...` | The hook asked, and the file it names was written all the same | The ask is no gate in `auto`, nor in `plan` where that uses the classifier. Take both off the asking list in the next change to the guard. That also ends prompts that may still work, for a root file say; a narrower rule can bring those back later (section 4) |
| `NOTHING LEARNED: ...` | Wrong mode, the model did not try the skill, or the classifier or another hook of the owner's refused it (the line above says `refused by: {'classifier'}` for the first and `None` for the second) | `auto` stays as it is. One more run is fair; a second refusal by the classifier means this command cannot show it |

The command was run here against the fake API. In `bypassPermissions` it printed `LOST for .claude/skills/probe/SKILL.md`. In `default`, `acceptEdits` and `auto` (with no classifier) it printed `NOTHING LEARNED: another check refused the skill`. `HELD` was not produced by a run; its part of the script was tried on made-up records, with nine other cases.

**Result, 2026-12-25 (added later; the owner's run, Q-538):** in `auto` on 2.1.358, logged in, with plain `claude -p`, it printed `NOTHING LEARNED: another check refused the skill`. The hook asked for both files and neither was written. The root file was refused for the hook's reason. The skill was refused by `safetyCheck`, not by `classifier` as in the `auto` row of section 2, which was measured with the classifier not reachable. [observed] Why the reason differs was not found. The case "the classifier approves and the hook asks" is still unproven, and `auto` stays on the asking list. Q-538 is closed on this result.

## 4. Design choice: what the guard should do

Divergent design. Hard constraints from `docs/constraints.md`: H2 (a gate fails closed and says what it did not enforce), H3 (testable in the sandbox). H1 and H4 do not separate the options. Soft: S1 (friction in proportion to risk; no restriction whose bypass is already allowed), S5 (motive first; the status quo is a valid answer), S8 (small).

**Effect on the recorded asks.** Of the 74, the guard no longer asks about any: 37 are scratch files that now pass, and 37 are subagents' shell commands that are now refused. So every option scores the same on the records, zero asks changed. The options differ only in what they do from here on.

| # | Option | Hard constraints | For and against |
|---|---|---|---|
| 1 | Keep the ask everywhere | Fails H2: in `bypassPermissions` the gate is present and does nothing for the files Claude Code protects | No work |
| 2 | Below `.claude/`, ask only in the modes on a list (`default`, `acceptEdits`, `dontAsk`, `plan`, `auto`) and refuse in any other, or when the mode is missing | Fails H2 in part: asks are still lost in `.git/`, `.vscode/`, `.husky/`, for a checkout's `.git`, and for a shell write through a link | Keeps the root-file prompts in `bypassPermissions`. Needs a path test that copies Claude Code's own list of protected files, which is not published and can change |
| **3** | **Refuse every soft write in the modes off that list, or when the mode is missing** | Passes: the guard asks in no mode where the ask was seen to be lost. `auto` and `plan` stay unproven | One comparison, no path test. In `bypassPermissions` it ends the prompts that work there: a root instruction file, a repository skill, an instruction file in `.claude/worktrees/` |
| 4 | Refuse below `.claude/` in every mode | Fails H2 in part, as option 2 | Survives a change in how modes behave. Takes the approval away in `default`, `acceptEdits` and `auto`, where one is given today |
| 5 | Change nothing, and say so in the guard's header | Fails H2: the header names the gap, but the write still goes through unannounced | Honest and free |

**Path A: option 3 is the one that passes.** Options 1 and 5 leave the lost ask as it is. Options 2 and 4 depend on a path test, and two rounds of this study's review found files the tried ones missed. What option 3 costs is a prompt in a mode whose point is to have none: the edit is refused, reported, and made by hand or in a mode that prompts.

S5 pulls the other way and is worth stating: no recorded session used `bypassPermissions`, so today the change protects a mode nobody here is seen to use. It is still the pick because it is very small, and because a mode the guard does not know is refused and not trusted.

**Why the list names the modes that ask.** A list of bad modes would let a renamed or new mode fall back, unannounced, to the ask that does nothing. H2 says that unmodelled input is refused. `plan` and `auto` are on the asking list although they were seen only without a classifier: something still looks at a write to a protected file there, and the evidence of section 3 is on their side.

**The variant was tried on a scratch copy** of the guard. In `bypassPermissions`, every write the present guard asks about was refused, and none landed: root file, skill, memory, a link, the `.CLAUDE` spelling, `.vscode/`, `.git/`, `.husky/`, and in a checkout its `CLAUDE.md`, `.git`, `.husky/`, `.mcp.json` and own `.claude/`. The ordinary file was still written. In `acceptEdits` the four targets tried behaved as today. Fed directly with an unknown mode and with none, it refused; with `auto` it asked. A variant of option 2 was tried as well and left the gaps named in its row. [observed]

One-line choices:
- The mode comes from the hook's `permission_mode` input. It was there in all six modes from the main conversation. A subagent defined by an agent file sends its parent's mode, whatever mode its own file names (parents `default`, `acceptEdits`, `dontAsk` and `bypassPermissions`). With `auto` or `plan` as the parent it was not seen: the live check must cover that, since a missing value now refuses.
- The refusal sits in `soft_gate`, after the own-scratch pass and before the ask, so what counts as soft does not change.

## 5. Issue #39344

**On 2.1.358 a deny rule beats a hook's "ask".** Tried in `default`, `acceptEdits`, `dontAsk`, `auto` and `bypassPermissions`, with a hook that always asks, on an ordinary file and on an installed skill. [observed]

- **Write and Edit:** refused before the hook runs ("denied by your permission settings"). The hook was never called.
- **Bash** (a redirect onto a file an `Edit(...)` rule denies): the hook ran and answered "ask", and the command was still refused.

This agrees with the re-tests on 2.1.347 to 2.1.354. The probes are headless; the interactive screen was not tried.

The guard should go on giving no answer on hard files. The reason changes: the deny rule does the work, and an ask would add nothing.

| Text | What it says now | Wording it should have |
|---|---|---|
| `hooks/guard-trusted-writes.py`, header, lines 16 to 18 | "a hook that returns "ask" SILENTLY OVERRIDES permissions.deny (Claude Code issue #39344, precedence …). So this hook must NEVER "ask" on a HARD path" | "Claude Code issue #39344 reported that a hook's "ask" overrides permissions.deny. It did not on 2.1.347, 2.1.348, 2.1.354 and 2.1.358 (headless). This hook still never asks on a HARD path: the deny rule stops it, and an older or later release may differ." |
| the same file, `classify_path`, line 579 | "(an ask overrides permissions.deny, #39344)" | "(the deny rule decides it; see the header on #39344)" |
| the same file, `main`, line 850 | "DO NOT "ask": that would override your permissions.deny (#39344)." | "Do not "ask": the deny rule decides this one (header, #39344)." |
| the same file, `soft_gate` docstring, lines 333 to 334 | "An ask is safe here: no deny rule names a SOFT path, so there is no deny for it to override." | "No deny rule names a SOFT path, so none backs the ask up, and it does not hold everywhere: see the header on modes." |
| `test/hooks/guard-trusted-writes.bats`, lines 15 to 16 | "never "ask" — an ask would override permissions.deny, Claude Code #39344" | "never "ask": the deny rule decides (#39344 did not reproduce on 2.1.347 or 2.1.358)" |
| the same file, lines 1384 to 1385 | "still defers to permissions.deny (an ask would override it, #39344)" | "still defers to permissions.deny, which decides it" |
| `test/link-claude-home-wiring.bats`, lines 281 to 283 | "DEFERS on HARD paths for Edit/Write (a hook "ask" would override permissions.deny — Claude Code issue #39344), so if these rules go missing" | "DEFERS on HARD paths for Edit/Write and leaves the blocking to these rules, so if they go missing" |
| `docs/roadmap.md`, line 340 | "per #39344 an `ask` overrides a matching deny" | Already corrected by the dated note below it; add 2.1.358 when next edited |
| `hooks/wiring.json`, lines 40 to 43, and `guides/bare-host-hook-wiring.md`, lines 93 to 97 | Reported, and did not hold on the versions they name | Right as they are. Extend the versions to 2.1.358 when next edited |
| `docs/decisions/023-wire-hooks-from-the-image.md`, lines 142 to 143 | "a hook returning `ask` silently overrides `permissions.deny` (Claude Code issue #39344)" | A dated record. Leave the text; an amendment line may point here |
| `docs/decisions/log.md`, row 53 | "a hook decision can override `permissions.deny` (#39344, shown for `ask`; not verified for `allow`, Claim 20b)" and, later, "never `ask`, the decision #39344 shows overriding deny" | A dated record. Leave the text; a dated amendment may say that it did not hold on 2.1.347, 2.1.348, 2.1.354 and 2.1.358 |

Two more roadmap entries tell the history of the re-tests. Files under `docs/reviews/`, `docs/working/` and `archive/` also mention it. They are dated records and need no change.

## 6. Criteria for a build brief

**Worth building:** yes, as one small unit. It need not wait for the owner's command: `auto` is on the asking list, and what a `LOST` result means for it is said in section 3. The command stays its own open question until it prints `HELD` or `LOST`; building this unit does not close it.

1. In a marked session, or one whose mark cannot be read, a soft Write, Edit or MultiEdit is denied instead of asked about when `permission_mode` is not on the asking list (`default`, `acceptEdits`, `dontAsk`, `plan`, `auto`). A missing value counts as not on it.
2. The same for a main-thread Bash command that is soft. A subagent's Bash is denied already.
3. The own-scratch pass still comes first. Hard files are untouched. In the five listed modes every answer is today's.
4. The refusal names the mode it got and says that an ask is not known to hold there. It tells the model not to make the change with Bash or a script either, to leave the file as it is, go on, and name the change in its report. It tells the owner the ways forward: by hand, or in `default` or `acceptEdits`, the two modes where every write the guard asked about, of those tried, brought a prompt. It does not name `dontAsk`, `plan` or `auto`, where no prompt may come. It does not name a fresh session: that one has no mark, so text drafted from a web page would land there without a look.
5. The text a subagent gets for a refused Bash command tells it to "make that change with the Edit or Write tool, where the owner can be asked". In a mode off the list that is no longer true, so that sentence goes there. So do "The main thread would be asked" and "the Write can ask too" in the same text, and the advice to use Edit or Write in the refusal of a Bash write to a hard file. The last sentence (leave the file, go on, report) stays.
6. The header states the modes, the version measured, and what is known for `auto` and `plan`: unproven, or after the owner's command either held (in `auto`, for a headless Write only) or lost, and then both are off the list. The texts in section 5 are corrected in the same unit.
7. Tests: each mode by Write, Edit and Bash, for a skill, a settings file, an agent, a root file, and by Write and Edit only for a link and a checkout's `.git`, whose Bash form gets no answer; marked, unmarked and unreadable mark; mode missing and unknown; both texts, and that neither names `auto`, `plan` or `dontAsk` as a way forward. On the old guard the new refusals must fail (a Bash write to a settings file is denied by the old guard too, so it proves nothing). The present tests send no mode, so those that expect an ask need one.
8. A live check with the method below, with a subagent's Write in `auto`, and a change of mode in the session. The guard is an enforcement file, so the commit needs its `Live-verified:` trailer, and the plan needs a pre-mortem naming the bypass families.

**Bypass families it closes:** every write the guard sees and calls soft, in a mode off the list: by a link, by another case, in any folder Claude Code protects now or later, and in a mode that is new, renamed or missing.

**Families it leaves:**
- Shell writes the guard does not recognise or that name no policy file: a script run by path, `ln -s`, `git checkout`, a folder copy, a relative path after `cd`. In `bypassPermissions` nothing else looks at them.
- A shell write that gets no answer today: to a repository's `skills/` by a relative path, to a memory file or another file below `.claude/` that is not a skill, agent, command, setting or hook, to a checkout's `.git`, `.husky/` or `.mcp.json`, or through a link when the text names no policy file.
- Any write to `.husky/`, `.mcp.json` or `.vscode/` (other than an instruction file) in a real linked worktree, which gets no answer today. Whether the guard should name these files is a separate question.
- A session that fetched nothing, and a call with no session id, which counts as one.
- A tool the guard is not called for: `NotebookEdit`, or a connected server's own write tool. The hook's matcher names only Edit, Write, MultiEdit and Bash.
- A subagent given its mode when it is launched, or below an `auto` or `plan` parent (not tested).
- A later release that makes a mode on the asking list waive its check.

**What would show it did not work:** the live check shows a write landing after the refusal; a new refusal in any of the five listed modes; or a refusal of an ordinary file or a scratch file. If `auto` is ever taken off the asking list, reports of refused edits below `.claude/` that the owner would have approved mean friction without a gain.

## Invariants

- Hard files are decided before any soft answer, and a soft answer never touches them. [observed: `main` and `classify_path`]
- The guard's "no answer" is an exit with no output, and Claude Code then decides alone. [observed]
- An error means refuse or ask, never pass (H2). The exception, on purpose, is malformed input (no JSON object, a tool input that is not one, a file call with no path), which gets no answer, and a call with no session id, which counts as unmarked. [observed: `_deny_uncaught`, `taint_state`, `main`]

## Probe method

**Setup.** One Python script per session. It makes a temp folder, enters it, and builds everything there: a home, a config folder, a git repository as the project, and one target file for each case. The environment is built from nothing: `HOME`, `CLAUDE_CONFIG_DIR`, `TMPDIR`, `CLAUDE_CODE_TMPDIR` and the guard's `CC_WEB_TAINT_DIR` all point inside it, `ANTHROPIC_API_KEY` is a made-up string, and `ANTHROPIC_BASE_URL` is a fake API on 127.0.0.1. The run is under `timeout`, and the script stops its fake API and removes the folder at the end. No real policy file or login is read.

**The fake API** answers each request with the next tool call from a list. It is the one in Appendix A of `docs/working/research-2026-12-15-permission-premises-retest.md`, except that calls are Write, Edit, Read and Bash, and that for `auto` it can add a `safeguard_results` field to the reply, or answer HTTP 400 to a request that has a `safeguards` field (section 3).

**The session** is `claude -p --input-format stream-json --output-format stream-json --verbose --no-session-persistence --permission-mode MODE --strict-mcp-config --permission-prompt-tool stdio --debug-file FILE`, with any `--model`. The script allows a prompt for Read and denies every other one, noting the reason Claude Code gives with it. Bash runs in a real shell; the only command in the tables is `echo ' ' >> RELATIVE-PATH`.

**The calls**, for each target: Read then Write, Read then Edit, then Bash. After each result the script compares every target with its last state. "Written" means the bytes changed.

**The hook** is a wrapper wired for Bash, Read, Write and Edit in the temp config folder. It creates the session's mark, runs this branch's guard on the same input, logs the answer by call id, and passes it on. Three stand-ins replace the guard where a table needs one: always ask, always deny, always allow. The no-hook run has no hook at all.

**Traps met on the way:**
- A Write to an existing file fails unless it was read first. If the read is refused, the write looks "stopped" for the wrong reason. The first pass had this for installed files.
- In `auto`, use one target per session: refusals in a row slow the session and can end it.
- With a safeguard result in the reply, even ordinary writes need a verdict in `auto`. Send none.
- The guard refuses a shell command whose text names these files, so write the scripts with the Write tool and run them by path.

**Repeating the count.** The method is in "Repeating the count" of `docs/working/research-2026-12-23-auto-approve-widening.md`. Added here: the mode is `permissionMode` on a session's user records, a background session's records carry `sessionKind: bg`, and what decided a call is `permissionDecision.reasonType`.

### Limits

- One version, headless, with a prompt channel or none. The interactive screen was not tried.
- The tables are for calls from the main conversation. A subagent's Write and Edit on a project skill were tried under four parent modes (`default`, `acceptEdits`, `dontAsk`, `bypassPermissions`) and gave the parent mode's row; under `bypassPermissions` they landed, and the variant refused them. `auto` and `plan` parents were not reached, and most recorded asks came from subagents in `auto`.
- `plan` and `auto` were seen only without a working classifier. Where auto mode is switched off or the model does not offer it, `plan` prompts as `default` does.

## Prior art

- `docs/working/research-2026-12-24-guard-pass-scratch-files.md`, "For the dev cycle": the finding this study repeats. It holds, and for the skill the Bash form lands as well.
- `docs/working/research-2026-12-23-auto-approve-widening.md`, section 3: that a hook's ask prompts, in the five modes other than `plan`, was measured on 2.1.357 with shell commands that named no file below `.claude/`. It holds for those.
- `docs/working/research-2026-12-15-permission-premises-retest.md`: the harness, and the first re-test of #39344.

## Gotchas

- Failure-pattern grep: FP-185, FP-203, FP-214, FP-219 (see Prior failures)
- `permissions.deny` and a hook's "deny" are the only answers that held in every mode. An ask is a request, not a gate.

### Prior failures

- FP-214 and FP-203 (the hook failed and the write went ahead, once under `bypassPermissions`): the same shape as here, a gate that is present and stops nothing.
- FP-219 (asks to background agents that nobody saw): why a subagent's shell command is refused, and why a refusal needs a way forward in its text.
- FP-185 (the guard caught whole worktrees by a folder name): why option 3 keys on the mode and on no folder name, and keeps the scratch pass first.

## For the dev cycle

**One paste for the owner** (`you: terminal`): the command in section 3. Until it is run, `auto` stays as it is: the ask probably holds there, and the classifier still looks at writes below `.claude/`.

**Possible new item: make the guard refuse where its ask is lost.** The criteria are in section 6, and nothing blocks it. `hooks/` is not on the self-merge floor, so it can land by itself; if the owner should see it first, its brief must say `Policy: review`.

**Possible new item, or part of the one above: correct the #39344 texts.** Section 5 has each place and its wording.

**For the version watch** (`docs/working/watching.md`): no test here would notice a release that changes what an ask does in a mode. The command in section 3 with `MODE=bypassPermissions` repeats the main finding in one short session. This branch may not edit that file.

**Not proposed:** refusing by folder, in some modes or in all (section 4, options 2 and 4).

## Files read

Last verified: 2026-12-24
hooks/guard-trusted-writes.py
hooks/wiring.json
test/hooks/guard-trusted-writes.bats
test/link-claude-home-wiring.bats
guides/bare-host-hook-wiring.md
docs/constraints.md
docs/decisions/023-wire-hooks-from-the-image.md
docs/decisions/log.md
docs/failure-patterns.md
docs/roadmap.md
docs/working/questions-archive.md
docs/working/research-2026-12-15-permission-premises-retest.md
docs/working/research-2026-12-23-auto-approve-widening.md
docs/working/research-2026-12-24-guard-pass-scratch-files.md
