# API Consistency Review: fix/loops-stuck-on-approval (confirming pass)

**Commit:** e5a0d1c2

**Scope:** `git diff main...HEAD` at e5a0d1c2, full branch
**Date:** 2026-12-23
**Based on:** the merged fact-check points in critic-brief2.txt, and pass 1's rubric and API review. I ran the guard on 13 calls and the replay script on a two-row fixture, both inside my scratch directory. I changed nothing in the checkout.

**Answer to the escalation:** the Write route problem is real but narrow, and I rate it Minor (finding 1). An ordinary scratch path gets no opinion. A Write below `.claude/`, or of a `.md`, `.txt` or suffixless file below a `skills`, `agents`, `commands` or `memories` folder, still asks. The refusal does not warn about this. It is not a reason to hold the merge.

### Baseline Conventions

- **Decision output.** The guard answers through one `emit(decision, reason)` JSON envelope, or stays silent for "no opinion". `live-verify-gate.sh` blocks with stderr and exit 2. `auto-approve-allowed-commands.sh` emits only `allow`.
- **Deny texts.** Each says what matched, states the rule, then gives a route per situation. A script is offered only as a read route.
- **Ask texts.** They address a reviewer ("Review it for ... before allowing"). In the tainted case they end with the fetch list.
- **Input fields.** They are read with `data.get(...)`, and a missing value never raises.
- **Scratch files in agent-facing docs.** The neighbouring rows of `guides/sandbox-tool-map.md` name the place: "a `$TMPDIR` file", "`$TMPDIR` or the session scratchpad".
- **Stored scripts.** They have a `usage:` line in the header and mostly positional arguments, without argument checks.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `SUBAGENT_BASH` | module constant | `WRITE_PRIMITIVE`, `SOFT_FRAG`, `HARD_FRAG` | `hooks/guard-trusted-writes.py` | Consistent |
| `subagent_bash` | optional parameter | `what`, `review`, `limit=200` | `hooks/guard-trusted-writes.py` | Consistent: snake_case, last, defaulted |
| `agent_id` | hook input field | `session_id`, `tool_name`, `tool_input` | `hooks/guard-trusted-writes.py` `main()` | Consistent: Claude Code's own name |
| `run-live.sh NEW_CHECKOUT BASE_COMMIT OUT_FILE` | stored script | the same three arguments | `runs/guard-taint-check-2026-12-15/run-live.sh.txt:7` | Consistent: identical |
| `replay.py GUARD SUBAGENTS_DIR` | stored script | `replay.py OLD_HOOK NEW_HOOK trusted\|untrusted` | `runs/auto-approve-narrowing-2026-12-22/replay.py.txt:4` | Consistent: hook path first |
| `--no-agent-id`, `--until=TIME`, `--list` | flags | `--control`, `--help` | `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:7` | Names consistent; handling is finding 2 |

### Findings

#### 1. The refusal's Write route does not say where the file may go, so following it can reach the unseen prompt

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:288-290`; same gap in `guides/sandbox-tool-map.md:44`
**Move:** 4, error consistency
**Confidence:** High on the behaviour (executed), Medium on how often it happens
**Legibility-target:** for-author

Evidence (`SUBAGENT_BASH`, truncated inside the string):
```
    "its own, use the Read tool. Put prose that names the file (a brief, a commit message), or "
    "a script that only reads it, in a file with the Write tool and pass that file by path, as "
```
Guide row, truncated: `put prose that names the file in a file with the Write tool and pass it by path`

Guard answers for a subagent's `Write` in a marked session:

| Target | Answer |
|---|---|
| `/tmp/x/msg`, a session scratchpad `msg.txt`, `docs/working/briefs/b.md` | no opinion |
| `skills/s/check.py` | no opinion |
| `~/.claude/jobs/j1/tmp/msg.txt` | ask |
| `.claude/msg.txt` in a project | ask |
| `skills/s/msg.txt`, `agents/brief.md` | ask |
| `CLAUDE.md` in a scratch folder | ask |

- **Why it matters here:** the hard deny gives the same advice without a place, so the wording follows a sibling. But this refusal exists to avoid an unseen prompt.
- **What the text leaves uncovered:** its closing advice ("If no one may be there to answer, leave the file as it is") follows the sentence about changing a policy file. An agent saving a commit message would not apply it.
- **How likely:** most scratch paths are safe. In `results/replay.txt`, 2 of the session's 202 Write calls ask.

**Recommendation:** Name the place, for example "in a file in your scratch directory (not under a `.claude`, `skills`, `agents`, `commands` or `memories` folder, where a Write asks too)". The guide row can be fixed now at no cost. The hook text is in an enforcement file, so changing it needs a new live run and trailer. Do it if the hook is edited for another reason, or file it.

#### 2. `replay.py` ignores a flag it does not recognise and prints counts for a different question

**Severity:** Minor
**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:18-20` and `:27`
**Move:** 4, error consistency
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence:
```
args = [a for a in sys.argv[1:] if not a.startswith("--")]
guard, root = args[0], pathlib.Path(args[1])
with_id, listing = "--no-agent-id" not in sys.argv, "--list" in sys.argv
until = next((parse(a[8:]) for a in sys.argv if a.startswith("--until=")), None)
```

On a fixture with one call before the cutoff and one after:

- `--until=TIME` counted 1 call.
- `--until TIME`, with a space, counted 2 and exited 0.
- A misspelled `--no-agentid` also exited 0, with `agent_id` set.

The summary line shows whether `agent_id` was set, but not the cutoff. The research document tells the next dev cycle to run this script. That run needs neither flag, so the exposure is small.

**Recommendation:** Exit with the usage line on any unknown `--` argument or a wrong number of positional ones, and print the cutoff in the summary line.

#### 3. The guide row leaves out the case where the command really changes the file

**Severity:** Informational
**Location:** `guides/sandbox-tool-map.md:44`
**Move:** 3, documentation drift
**Confidence:** High on the omission, Low on impact
**Legibility-target:** for-author

Evidence (truncated): `Split the read from the write; read with the Read tool; put prose that names the file in a file with the Write tool and pass it by path`

The refusal sends a real change to Edit or Write, or to the report if nobody can answer. The row covers only commands that read or name the file. The refusal reaches the agent first, so little is lost.

**Recommendation:** If the row is edited for finding 1, add "for a real change use Edit or Write, which still asks, or leave it and report it".

### What Looks Good

- **Pass 1's API findings.** Findings 1 to 4 are resolved in the text at HEAD. The refusal states its rule and limits the script route to reading. The guide has a row, the fetch-list descriptions are true again, and an unreadable marker's error is to be reported. Finding 5 (`--body-file`) is Won't-Fix, and I agree.
- **Envelope and signature.** The refusal uses the existing `emit` envelope, and the file-tool caller of `soft_gate` is unaffected. (route: code-fact-check)
- **Routes that work.** `git commit -F <file>` and `python3 <script>` by path get no opinion for a subagent in a marked session, even when the message file is under `~/.claude/jobs`. Only the Write that creates it there asks. (route: code-fact-check)
- **Ask and deny differ for a reason.** The ask lists fetches for a person. The refusal leaves them out for a model, and a comment says why.
- **Documents.** The README, both operator guides and the marker's message describe the split between main thread and subagent. I found no other current guide, workflow or skill that contradicts it. `docs/roadmap.md:344-345` still says "ask" without the subagent case, but it is a planning note.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Write route names no safe place, so it can reach the unseen prompt | Minor | `hooks/guard-trusted-writes.py:288-290`; `guides/sandbox-tool-map.md:44` | High / Medium |
| 2 | `replay.py` silently ignores unknown flags | Minor | `runs/guard-subagent-deny-2026-12-23/replay.py.txt:18-20`, `:27` | High |
| 3 | Guide row omits the real-change route | Informational | `guides/sandbox-tool-map.md:44` | High / Low |

### Overall Assessment

The change is consistent with the guard's existing contract, and I found nothing Breaking or Inconsistent. The intended narrowing from ask to deny, for one caller and one tool, is documented where operators and agents look. All three findings can be fixed in place, and none needs to hold the merge. Only the hook half of finding 1 would cost a new live run.

## Goal-Alignment Note

- **Success criterion:** "an API consistency review in the skill's format, returned as your final message."
- **Answered:** I compared the refusal with the guard's other deny and ask texts and with the other deciding hooks. I also checked the input field, the stored scripts' command lines and the documents that describe the rule. The Write-route escalation is answered in finding 1.
- **Out of scope:** exploitability, performance, and the fact-check's other points, which I did not refile. I did not run `run-live.sh.txt`, as instructed.
- **Escalate:** nothing.
