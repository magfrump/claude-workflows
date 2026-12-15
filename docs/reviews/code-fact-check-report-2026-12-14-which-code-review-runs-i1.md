Commit: 02f2e135

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-which-code-review-runs`)
**Scope:** branch diff `main...HEAD` on research/which-code-review-runs: one new file, `docs/working/research-2026-12-15-which-code-review-runs.md` (109 lines), checked against the saved probe outputs, the probe scripts, the Claude Code 2.1.347 binary and CLI help, and the repo files it cites
**Checked:** 2026-12-14
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 28
**Summary:** 20 verified, 5 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) was read first. No claim here matches a logged pattern. The nearest family is "a count claimed in prose does not match the artifact" (entries at `docs/reviews/hallucination-patterns.md:28` and `:30`). Claim 7 is a mislabelled measurement in that family, not a fabrication.

Probe outputs live in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/probes/` (written `PROBES/` below). This review's own working files and captured outputs live in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/review1/fc/` (written `FC/` below). No `claude -p` call was made. The only `claude` invocations were `claude --version` and `claude --help`, which spend no quota.

**Executed-evidence provenance (shared by every claim marked `executed`):**
- `python3 -I an.py > an.out` parses every event of the four probe JSONL files: init `slash_commands` and `skills`, and each result envelope. Run in `FC/`, exit 0.
- `python3 -I sz.py > sz.out` gives the sizes of the expanded user messages. Run in `FC/`, exit 0, at 2026-12-15T01:33:45Z (UTC; 2026-12-14 local).
- `python3 -I um.py PROBES/<run>.jsonl <prefix>` extracted the message texts to `FC/{st,sm,ty,bl}_ev*_*.txt`. Run in `FC/`, exit 0.
- A grep loop over those extracts wrote `FC/strings.out`. Exit 0.
- `rg -a -o -F <string> .../claude-code/bin/claude.exe` wrote `FC/bin.out`. Run in `FC/`, exit 0.
- `timeout 20 claude --version` printed `2.1.347 (Claude Code)`, exit 0. `timeout 60 claude --help` was also run.

None of these inputs varies with time. The probe files are fixed artifacts, written Dec 14 17:27–17:29 local.

---

## Claim 1: "Motive: roadmap Now item, triage `docs/working/triage-2026-12-14-duet-audits.md` item A3 (drift audit finding 4)."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:5`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the item's identity and where it sat in the roadmap; does not establish anything about the item's priority.
**Legibility-target:** the dev-cycle orchestrator, which closes the roadmap item

The triage item is real. `docs/working/triage-2026-12-14-duet-audits.md:56` reads: "**A3 · Does the harness `code-review` or the built-in `/code-review` win?** ([D4], collision-related)". The roadmap entry was under `## Now` before dispatch (`git show dfcea810^:docs/roadmap.md`, line 43, under `## Now` at line 12). At this branch's base, 456a58f6, it sits under `## In flight` (`docs/roadmap.md:46` `## In flight`, `:48` "**Agent: which `code-review` runs, ...**"). The precise wording is "roadmap In-flight item (filed as a Now item)". The doc copies the brief's wording (`docs/working/briefs/2026-12-15-which-code-review-runs.md:12` "Roadmap Now item"). Nobody acting on the doc is misled.

**Evidence:** `docs/working/triage-2026-12-14-duet-audits.md:56`, `docs/roadmap.md:46-48`, `git show dfcea810^:docs/roadmap.md` (line 43)

---

## Claim 2: "On Claude Code **2.1.347**, the version in the container today" / "`claude --version` inside the container: `2.1.347 (Claude Code)`. Each run's `system/init` event also reports `claude_code_version: 2.1.347`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`, `:60`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the version string from the CLI and from all four init events; does not establish the version that ran the interactive TTY probe. That capture records no version, though it ran in the same container the same minute.
**Legibility-target:** whoever reruns the check after a Claude Code bump

`timeout 20 claude --version` printed `2.1.347 (Claude Code)` (exit 0, 2026-12-15T01:33Z). `FC/an.out` shows `init ver 2.1.347` for baseline, typed, skilltool and safemode-typed. The init lines are at `PROBES/baseline.jsonl:1`, `PROBES/typed.jsonl:1`, `PROBES/skilltool.jsonl:1` and `PROBES/safemode-typed.jsonl:4`.

**Evidence:** `PROBES/baseline.jsonl:1`, `PROBES/typed.jsonl:1`, `PROBES/skilltool.jsonl:1`, `PROBES/safemode-typed.jsonl:4`, `FC/an.out`

---

## Claim 3: "(`~/.claude/skills/code-review/SKILL.md`, which links to the root-owned `/opt/claude-workflows/skills/`)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where the path resolves and who owns the target; does not establish anything about other users' containers.
**Legibility-target:** a maintainer tracing where the loaded skill text comes from

The link is the skills directory, not `SKILL.md`. `ls -ld ~/.claude/skills` gives `lrwxrwxrwx 1 node node 28 Dec 14 14:53 /home/node/.claude/skills -> /opt/claude-workflows/skills`. `~/.claude/skills/code-review` is a real `dr-xr-xr-x root root` directory inside that target, and `stat` on `/opt/claude-workflows/skills/code-review/SKILL.md` gives `root regular file`. Precise version: "`~/.claude/skills` is a symlink to the root-owned `/opt/claude-workflows/skills/`". The resolved file and its owner are as stated.

**Evidence:** `ls -ld ~/.claude/skills ~/.claude/skills/code-review`, `readlink -f ~/.claude/skills/code-review` → `/opt/claude-workflows/skills/code-review`

---

## Claim 4: "Its own registry shows only one `code-review`." / "In none of these runs does `slash_commands` or `skills` list `code-review` twice."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`, `:73`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the init `slash_commands` and `skills` lists of all four headless runs; does not establish that the `terminal_slash_commands` list (a separate init key) or the TTY session's registry has no duplicate. The TTY session is covered by Claim 8.
**Legibility-target:** the dev-cycle orchestrator closing A3

`FC/an.out` records `cr count 1` in `slash_commands` and `cr in skills 1` for every run. The list sizes are slash 98 and skills 61 in the normal runs, slash 57 and skills 21 under safe mode.

**Evidence:** `PROBES/*.jsonl` init lines (see Claim 2), `FC/an.out`

---

## Claim 5: "(a) Skill tool called with `code-review` | harness skill | The tool's loaded text opens `Base directory for this skill: /home/node/.claude/skills/code-review` and contains `# Code Review Orchestrator`. It does not contain `REVIEW.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text the Skill tool injected in the one skilltool run; does not establish what happens when the model calls the Skill tool without being told to (the probe prompt named the tool and the skill explicitly).
**Legibility-target:** the dev-cycle orchestrator closing A3

`PROBES/skilltool.jsonl:5` is a synthetic user message whose text begins "`Base directory for this skill: /home/node/.claude/skills/code-review`" (extracted to `FC/st_ev4_text.txt`, line 1). `# Code Review Orchestrator` is at `FC/st_ev4_text.txt:32`. `FC/strings.out` reads `REVIEW.md builtin=1 harness=0` and `# Code Review Orchestrator builtin=0 harness=1`.

**Evidence:** `PROBES/skilltool.jsonl:5`, `FC/st_ev4_text.txt:1`, `FC/st_ev4_text.txt:32`, `FC/strings.out`

---

## Claim 6: "Typing `/code-review` adds 37,854 input tokens over a baseline prompt. That matches the 106,292-byte harness SKILL.md (2.81 bytes per token)."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:16` (numbers repeated at `:66-67`)
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two `cache_creation_input_tokens` values, their difference, the SKILL.md byte count and the ratio; does not establish 2.81 bytes per token as an independent property of the tokenizer. The ratio is derived from these same two numbers, so "matches" is a consistency check. What makes the probe discriminate is that the alternative (the built-in, about 2.5k tokens) is 15 times smaller.
**Legibility-target:** whoever reruns the check after a Claude Code bump

Baseline result (`PROBES/baseline.jsonl:4`): `'cache_creation_input_tokens': 16447`. Typed result (`PROBES/typed.jsonl:14`): `'cache_creation_input_tokens': 54301`. 54,301 − 16,447 = 37,854. `wc -c ~/.claude/skills/code-review/SKILL.md` gives `106292`, and 106,292 / 37,854 = 2.808, computed with python3.

**Evidence:** `PROBES/baseline.jsonl:4`, `PROBES/typed.jsonl:14`, `FC/an.out`, `~/.claude/skills/code-review/SKILL.md` (byte count)

---

## Claim 7: "The built-in's prompt is 7,147 bytes, about 2.5k tokens."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:16`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size of the built-in expansion captured in the safe-mode run; does not establish the built-in prompt's size at other effort levels. The captured prompt opens "high effort", and other levels may expand to a different text.
**Legibility-target:** whoever reruns the check and compares sizes

`FC/sz.out` for `PROBES/safemode-typed.jsonl:5`: `text chars 6876 bytes 6912 json 7121 json noascii 7031 json block 7147`. 7,147 is the length of the JSON-encoded content block (`{"type":"text","text":...}`), not the prompt's byte size. The prompt is 6,912 UTF-8 bytes (6,876 characters). The conclusion stands: 6,912 / 2.81 ≈ 2,460 tokens, still "about 2.5k". Line 68 uses the same JSON-block measure for the harness text ("108,918 JSON characters"), and labels it correctly there. Line 16 should read "6,912 bytes" or "7,147 JSON characters".

**Evidence:** `PROBES/safemode-typed.jsonl:5`, `FC/sz.out`, `FC/sm_ev4_text.txt`

---

## Claim 8: "(b') `/code-review` in the interactive `/` menu ... Typing `/code-rev` in the TUI lists one `/code-review` entry, and its description is the harness skill's ("Orchestrate a full code review: code-fact-check, ...")."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium. The capture is a raw ANSI stream and was decoded by stripping escape sequences.
**Verification mode:** executed
**Scope:** Covers the menu as filtered by `/code-rev` in one TTY session; does not establish which command runs if Enter is pressed (not done, by design). It also does not establish what the `3 free /ultrareview ·` badge on the same row means. The doc does not mention it.
**Legibility-target:** the owner, who uses the interactive menu

After the escapes are stripped, `PROBES/tty.raw.after` shows a single row: `❯ /code-review    3 free /ultrareview · Orchestrate a full code review: code-fact-check, then security, performance, API-consistency and diff-selected critics in parallel, ...`. The next rows are `/loop` and `/dev-cycle`, and a later redraw repeats the same single `/code-review` row. In the raw bytes, `/code-review` occurs once, and `Orchestrate a full` twice (one per redraw). The badge is relevant to Claim 18: Claude Code ties this row to `/ultrareview` in its UI.

**Evidence:** `PROBES/tty.raw.after`, `PROBES/tty_probe.py:1-26`

---

## Claim 9a: "The workflows tell an agent to run `/code-review --loop-pass`"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:18`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the literal call text in both workflow files; does not establish how often build loops actually take either file's wording.
**Legibility-target:** a maintainer checking which file owns the call

`workflows/pr-prep.md:181` reads "- **Code review** (`/code-review --loop-pass`) — multi-critic structural review ...", and `:259` reads "Run `/code-review --loop-pass --range <sha>..HEAD`". `workflows/review-fix-loop.md` never writes `/code-review`. Its only `--loop-pass` mention is ownership text at `:8`: "The code-review skill owns the tier definitions ..., and `--loop-pass`." The precise version is "`workflows/pr-prep.md` tells an agent to run `/code-review --loop-pass`, and `review-fix-loop.md` defers to it". The brief uses the same pairing (`docs/working/briefs/2026-12-15-which-code-review-runs.md:17`).

**Evidence:** `workflows/pr-prep.md:181`, `workflows/pr-prep.md:259`, `workflows/review-fix-loop.md:8`

---

## Claim 9b: "but an agent cannot type a slash command. It invokes the Skill tool, which is path (a)."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers an agent session whose tool list has the Skill tool and no slash-command tool, as here; does not establish this for sessions configured differently. No probe had an agent read pr-prep and choose the call itself, and the skilltool probe was told to call the Skill tool.
**Legibility-target:** the dev-cycle orchestrator

This reviewer's own session shows the mechanism. The Skill tool's description says "Users may also ask for one by name (`/<name>`, ...); that's a request to invoke it", and the tool list holds no tool that runs a typed slash command. Quoting this is impractical (paraphrased — no quote available because the evidence is the reviewing session's own tool schema, not a repository file). The saved skilltool run confirms that this call reaches the harness skill (Claim 5).

**Evidence:** `PROBES/skilltool.jsonl:2` (tool_use `{"skill": "code-review", "args": "--loop-pass"}`), `PROBES/skilltool.jsonl:5`

---

## Claim 10: "Control: under `--safe-mode`, which turns off user skills, the same typed `/code-review` expands to the **built-in** prompt. That prompt begins ``high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings``, contains `REVIEW.md`, and has neither `# Code Review Orchestrator` nor `code-fact-check`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the expansion text and the `--safe-mode` help wording; does not establish that the built-in runs in the main thread. The expansion arrived as a forked agent (`"parent_tool_use_id": "forked-command-code-review"`, `subagent_type: general-purpose`), which the doc does not mention. The prompt string was also not found as a plain literal in the binary.
**Legibility-target:** whoever reruns the control

`FC/sm_ev4_text.txt` line 1 is `` `high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings` ``. `FC/strings.out` gives `REVIEW.md builtin=1`, `git diff origin/HEAD...HEAD builtin=1`, `# Code Review Orchestrator builtin=0` and `code-fact-check builtin=0`. `claude --help`: "`--safe-mode  Start with all customizations (CLAUDE.md, skills, installed plugins, hooks, ...) disabled`" (excerpt ends mid-entry; the entry continues with admin-managed exceptions — read). Under safe mode `skills` drops to 21 entries, and `code-review` sits among the bundled entries (`'verify', 'debug', 'code-review', 'simplify'`).

**Evidence:** `PROBES/safemode-typed.jsonl:4-5`, `FC/sm_ev4_text.txt:1`, `FC/strings.out`, `FC/sz.out`, `FC/an.out`

---

## Claim 11: Method paragraph: fresh `mktemp -d` entered with `cd` in the same script, aborting on failure; throwaway repo with one commit of `calc.py` plus one uncommitted edit; `timeout 300`; `--no-session-persistence --strict-mcp-config --max-budget-usd 1`; stream-JSON; no `--bare`; `--tools ""` for typed and baseline, `--tools "Skill"` for skilltool; temp dirs removed afterwards.

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:26`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved script's text and the removal of the four temp dirs; does not establish "Nothing was written into `~/.claude/` by hand", which is an absence of action nothing records.
**Legibility-target:** a reviewer checking the probes against the repo's headless-call rule

`PROBES/probe.sh` has `T=$(mktemp -d) || exit 1` and `cd "$T" || exit 1`. The common flags are `-p --output-format stream-json --verbose --no-session-persistence --strict-mcp-config --max-budget-usd 1`. Each call is `timeout 300 claude "${args[@]}"`, and no line contains `--bare`. The four `.exit` files record `tmp=/tmp/tmp.LC1YDRVk0e`, `/tmp/tmp.0tL9HOXwPu`, `/tmp/tmp.fmg0ZZnDkk` and `/tmp/tmp.6JoUKH9Bvf`, and `ls -d` on each returns "No such file or directory". The safemode-typed run also uses `--tools ""`, which the doc's list leaves out but does not contradict.

**Evidence:** `PROBES/probe.sh:1-25`, `PROBES/{baseline,typed,skilltool,safemode-typed}.exit`

---

## Claim 12: The script quoted under "Method" is the probe that ran.

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the doc's script against the saved `PROBES/probe.sh`; does not establish that the typed run (`.exit` at 17:27) used this exact file. `probe.sh`'s mtime is 17:28, so the file was rewritten after that run. Only a comment line differs now, and nothing shows what changed at 17:28.
**Legibility-target:** whoever reruns the probe

`diff` of doc lines 29-53 against `PROBES/probe.sh` shows one difference, the usage comment: the doc's `(MODE: typed | skilltool | safemode-typed | baseline)` against the file's `(MODE: typed | skilltool | safemode-typed)`. The `baseline)` case is present in both. Every executable line matches.

**Evidence:** `PROBES/probe.sh:2`, `docs/working/research-2026-12-15-which-code-review-runs.md:30`

---

## Claim 13: "The prompt goes in on stdin, not as an argument, because `--tools` is variadic and would take a following argument as a tool name."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:56`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the documented arity of `--tools`; does not establish, by a run, that a trailing positional would be swallowed. That was not tested, because it would spend quota.
**Legibility-target:** whoever edits the probe script

`claude --help` prints `--tools <tools...>  Built-in tools to make available: "" for none, "default" for the default set, or tool names`. The `<tools...>` form marks a variadic option.

**Evidence:** `claude --help` output (help lines 260-262)

---

## Claim 14: "The interactive menu probe used Python's `pty` module. It started `claude --strict-mcp-config` in this worktree, typed `/code-rev` **without pressing Enter** ... saved the screen, then killed the process by its PID."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script's behaviour; does not establish that the cwd argument was this worktree. That argument is a command-line parameter and is not recorded anywhere.
**Legibility-target:** a reviewer checking quota spend and process hygiene

`PROBES/tty_probe.py:4` `pid, fd = pty.fork()`. `:8` `os.execvp("claude", ["claude", "--strict-mcp-config"])`. `:21-22` `for ch in "/code-rev": os.write(fd, ch.encode()); pump(0.3)`: no `\r` or `\n` is written. `:25` `os.kill(pid, signal.SIGKILL)`.

**Evidence:** `PROBES/tty_probe.py:1-26`

---

## Claim 15: The four rows of the evidence table: envelopes (`false / success / 1`, `false / success / 1`, `false / success / 3`, `false / success / 0`), `code-review` once in `slash_commands`, key observations (baseline reply `OK`; typed reply vocabulary "3 fact-check replicates plus up to 3 critics", "`--range`/`--files`", "rubric"; skilltool tool use, `Launching skill: code-review`, next user message 108,918 JSON characters; safemode 21 vs 61 skills, `REVIEW.md`, `git diff origin/HEAD...HEAD`, `[reasoning_extraction]`), and costs 0.132 / 0.465 / 0.513 / 0.061.

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:66-69`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell against the saved envelopes and messages; does not establish that the typed reply's vocabulary proves the skill loaded. That rests on the token delta (Claim 6). It also does not establish that the typed reply is otherwise sound. With `--tools ""` the model wrote fake `<invoke name="Bash">` blocks as text (`PROBES/typed.jsonl:5`), and then described a diff with a docstring the probe's `calc.py` never had. The doc does not mention this, and the run's verdict does not depend on it.
**Legibility-target:** the dev-cycle orchestrator, and whoever reruns the probes

The result envelopes, from `FC/an.out`:
- `PROBES/baseline.jsonl:4` has `'is_error': False, 'subtype': 'success', 'num_turns': 1, 'total_cost_usd': 0.1317938, 'result': 'OK'`.
- `PROBES/typed.jsonl:14` has `False, 'success', 1, 0.4653858`, and its result contains "A full run means 3 fact-check replicates plus up to 3 critics" and "(or pass `--range`/`--files calc.py`)".
- `PROBES/skilltool.jsonl:10` has `False, 'success', 3, 0.512803, 'DONE'`.
- `PROBES/safemode-typed.jsonl:7` has `False, 'success', 0, 0.0612158`, and its result contains "Details: `[reasoning_extraction]`".

The skilltool messages: `PROBES/skilltool.jsonl:2` is the tool_use `{"skill": "code-review", "args": "--loop-pass"}`, `:4` is the tool_result `"Launching skill: code-review"`, and `FC/sz.out` gives `json block 108918` for `:5`. `FC/strings.out` shows that `rubric`, `replicates` and `--range` occur 0 times in the built-in prompt and 67, 21 and 6 times in the harness text. That supports "vocabulary found only in the harness skill" as far as the two candidates go.

**Evidence:** `PROBES/baseline.jsonl:4`, `PROBES/typed.jsonl:5`, `PROBES/typed.jsonl:14`, `PROBES/skilltool.jsonl:2-10`, `PROBES/safemode-typed.jsonl:4-7`, `FC/an.out`, `FC/sz.out`, `FC/strings.out`

---

## Claim 16: "Total probe spend: about $1.17 API-equivalent, from the owner's subscription quota."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:71`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sum of the four `total_cost_usd` values; does not establish the quota cost of the TTY probe, which sent nothing to the model.
**Legibility-target:** the owner, who pays the quota

0.1317938 + 0.4653858 + 0.512803 + 0.0612158 = 1.1712, computed with python3. `PROBES/typed.jsonl:13` is a `rate_limit_event` with `"rateLimitType": "seven_day"` and `"overageStatus": "rejected"`, which is subscription-quota accounting.

**Evidence:** `PROBES/*.jsonl` result lines, `PROBES/typed.jsonl:13`

---

## Claim 17: "The name collision is resolved when the registry is built, and the user skill takes the slot."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:73`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium. The timing ("when the registry is built") is inferred from the init output, not read from code.
**Verification mode:** executed
**Scope:** Covers the observable fact that the init registry holds one entry, and that it is the user skill (normal mode) or the bundled one (safe mode); does not establish the internal resolution order or that it is stable across versions.
**Legibility-target:** whoever reruns the check after a bump

In normal mode `skills` lists `code-review` once, among the user skills (`'code-fact-check', 'code-review', 'codebase-onboarding'`), and not in the bundled run (`'verify', 'debug', 'simplify'`). In safe mode it appears in the bundled run (`'verify', 'debug', 'code-review', 'simplify'`). Both lists are in `FC/an.out`.

**Evidence:** `PROBES/baseline.jsonl:1`, `PROBES/safemode-typed.jsonl:4`, `FC/an.out`

---

## Claim 18: "The built-in sits next to it in the registry as `ultrareview` and `security-review`, and those are not affected."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:73`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the registry placement of `ultrareview`, `security-review` and the built-in `code-review`; does not establish what the doc meant to say. A likely intended reading is "the built-in's sibling commands `ultrareview` and `security-review` stay registered".
**Legibility-target:** any reader of the verdict section, who could take `ultrareview` to be the built-in `/code-review` under another name

As written, the sentence says the built-in `/code-review` is registered under the names `ultrareview` and `security-review`. The registries contradict that. `ultrareview` and `security-review` are separate entries, present in both modes and in the same place: normal-mode `slash_commands` ends `... 'rename', 'ultrareview', 'security-review', 'usage-credits' ...`, and the safe-mode list ends the same way. When the built-in `code-review` does appear (safe mode), it is its own entry at a different spot: `['compact', 'clear', 'goal', 'usage', 'code-review', 'advisor', ...]`. Neither list has the built-in "sitting as" those names. "Not affected" holds: both are present in every run. The TTY row's `3 free /ultrareview ·` badge (Claim 8) is a UI link between the two commands, not a registry alias. Suggested fix: "Claude Code's other review commands, `ultrareview` and `security-review`, are separate registry entries and are present in every run."

**Evidence:** `PROBES/baseline.jsonl:1`, `PROBES/safemode-typed.jsonl:4`, `FC/an.out`, `PROBES/tty.raw.after`

---

## Claim 19: The 2.1.347 binary contains "A custom /code-review, such as one in the managed settings folder, replaced Claude Code's own, so the eval can't read its findings. Rename or remove it" and "a custom /code-review may have replaced it".

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both strings being present verbatim; does not establish the doc's inference ("Claude Code expects a custom skill to override the built-in") outside the eval feature where the strings live. The first string continues ", or ask your admin to, then run the eval again", and both sit among eval-builder messages.
**Legibility-target:** a reader weighing the static evidence

`rg -a -o -F` on `/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe` returned both strings (`FC/bin.out`). The wider match context was `...replaced Claude Code's own, so the eval can't read its findings. Rename or remove it, or ask your admin to, then run the eval again.` and `...but its prompt isn't Claude Code's own, so a custom /code-review may have replaced it`.

**Evidence:** `.../claude-code/bin/claude.exe` (binary, no line numbers), `FC/bin.out`

---

## Claim 20: "Finding 4 of the drift audit ... paraphrases 2.1.346 as 'fixed the / menu running a same-name skill instead of the built-in'. On 2.1.347 the menu does not offer the built-in at all: it lists the harness skill alone."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:79`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the audit's wording and the menu observation (Claim 8); does not establish what the 2.1.346 changelog line says, which the doc itself states was not re-read.
**Legibility-target:** the dev-cycle orchestrator weighing the residual risk

`docs/working/feedback/claude-workflows upstream-drift audit.md:213`: "| 4 | Functional conflict | 2.1.328 (Nov 18) to 2.1.334 (Dec 1): built-in /code-review grows (bugs plus CLAUDE.md violations, whole branch, REVIEW.md). 2.1.346: fixed the / menu running a same-name skill instead of the built-in. |" (excerpt ends at that cell; the row continues with columns for affected harness parts, confidence and action — read).

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:213`, `PROBES/tty.raw.after`

---

## Claim 21: "**FP-067** (`builtin-name-collision-disguises-missing-skill`, ref 2112dcb): the built-ins `review`/`security-review` once hid the fact that the harness skills were not installed at all, because the names read alike."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pattern's slug and ref, and the commit's description of the incident; does not establish anything beyond what commit 2112dcb records.
**Legibility-target:** a future agent searching failure patterns

`docs/failure-patterns.md:209`: "- **FP-067** 2026-07-29 symptom:builtin-name-collision-disguises-missing-skill cause:environment-divergence fix:verify-the-artifact ref:2112dcb". Commit 2112dcb's body: "`claude -p` listed only Claude Code built-ins, none of the repo's 25 skills. Two things disguised it: the built-ins `review`/`security-review` read like `code-review`/`security-reviewer`" (excerpt ends mid-paragraph; it continues with the $PWD-relative critic reads — read).

**Evidence:** `docs/failure-patterns.md:209`, `git show 2112dcb`

---

## Claim 22: "Grep used: `grep -inE 'code-review|skill tool|built-?in|slash|name clash|shadow|collid|headless' docs/failure-patterns.md`. It also matched FP-049, FP-075, FP-076, FP-097 and a table row; all are about mounts or headless auth/permissions and do not bear on name resolution."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:87`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's match set and each match's subject; does not establish that a different grep would have found nothing more.
**Legibility-target:** the merge gate's failure-pattern check

Running the stated grep returns exactly lines 76, 191 (FP-049), 209 (FP-067), 217 (FP-075), 218 (FP-076) and 239 (FP-097). The match list is right. One part of the characterization is off: the table row is `docs/failure-patterns.md:76` "`| 4 | `delimiter-handling` | a delimiter collided, was discarded downstream, or carried two meanings |`", which concerns delimiters, not mounts or headless auth. FP-049 (`tmpfs-mount-order-shadows-bind-hiding-script`) concerns mounts, and FP-075/076/097 concern headless sessions. The conclusion, that none bear on name resolution, holds. Precise version: "...and a table row (delimiter collisions); none bear on name resolution."

**Evidence:** `docs/failure-patterns.md:76`, `:191`, `:217-218`, `:239`

---

## Claim 23: "No statement in `guides/` or `docs/` (outside `docs/decisions/`) says the built-in wins. The drift audit's assumption A7 ('Harness skill names (e.g. code-review) don't collide with built-in or bundled commands') is literally false, since the names do collide ..."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:99`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium. This is an absence claim, checked with one regex family.
**Verification mode:** executed
**Scope:** Covers the A7 quote and a grep for built-in-wins phrasing; does not establish that no paraphrased statement of the same idea exists elsewhere in the tree.
**Legibility-target:** the dev-cycle orchestrator (acceptance criterion 5 of the brief)

`docs/working/feedback/claude-workflows upstream-drift audit.md:147-148`: " A7 Harness skill names (e.g. code-review) don't collide with built-in or\n    bundled commands." (the doc joins the wrapped line). `rg -n -i 'built-?in (/)?code-review (wins|runs|takes)|built-?in wins' guides docs -g '!docs/decisions/**'` matched only conditional statements in the brief ("If the built-in wins anywhere ...") and in the doc itself.

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:147-148`, `docs/working/briefs/2026-12-15-which-code-review-runs.md:12`

---

## Claim 24a: "The rubric is `docs/reviews/code-review-rubric-2026-12-15-which-code-review-runs.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:103`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the named path against the skill's naming rule; does not establish which file the passes will actually write. The section is a forward statement written before the passes.
**Legibility-target:** the dev cycle's merge check, and any reader who follows the link

`~/.claude/skills/code-review/references/rubric.md:9-11`: "Save this as `docs/reviews/code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md` ..., where `<branch-slug>` is the branch name with `/` replaced by `-`." For branch `research/which-code-review-runs`, reviewed on 2026-12-14, the rule gives `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`. The named path drops the `research-` prefix and uses the brief's date (2026-12-15, a UTC iteration stamp) instead of the review date. A reader or gate that follows the link will find no file.

**Evidence:** `~/.claude/skills/code-review/references/rubric.md:9-11`

---

## Claim 24b: "Each review pass of pr-prep's review-fix loop was a run of the Skill tool with `code-review`. The loaded text opened `Base directory for this skill: ...` and contained `# Code Review Orchestrator`, so the passes ran the **harness skill**" (also at `:18`: "This loop's own review passes went that way and loaded the harness skill").

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:103`, `:18`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing yet; does not establish that the passes ran the harness skill. Reading it would need the orchestrating session's transcript of the Skill tool result for each pass.
**Legibility-target:** the dev-cycle orchestrator (acceptance criterion 6 of the brief)

The statement is in the past tense but was written before the passes (the caller's brief says so). This fact-check is a subagent the orchestrator dispatched, and it has no view of how the orchestrator loaded `code-review` (paraphrased — no quote available because the evidence would be the orchestrating session's tool transcript, which no file in reach records). It becomes checkable once the loop closes: the orchestrator should confirm the Skill tool result for each pass before merging.

**Evidence:** `docs/working/research-2026-12-15-which-code-review-runs.md:103`, `docs/working/briefs/2026-12-15-which-code-review-runs.md:20`

---

## Claim 25: "A cheap recheck exists: the `skilltool` probe above. It costs about $0.5"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:108`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cost of the one recorded run; does not establish the cost on later versions or with a larger SKILL.md.
**Legibility-target:** the dev-cycle orchestrator deciding whether to file a watch

`PROBES/skilltool.jsonl:10`: `'total_cost_usd': 0.512803`.

**Evidence:** `PROBES/skilltool.jsonl:10`

---

## Claim 26: "the `/code-review` description in the init event's `slash_commands` is not exposed, but the TUI menu and the Skill tool listing both show the description."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the init `slash_commands` shape and the TUI row; does not establish what text the Skill tool listing shows. That text was not captured in any probe file. It does match the reviewing session's own skill listing (paraphrased — no quote available because the listing belongs to this session's system context, not to a file).
**Legibility-target:** whoever picks up the model-free health-check idea

`FC/an.out` shows `slash_commands` as a flat list of name strings, `['ai-personas-critique', 'api-consistency-reviewer', ...]`, with no descriptions. The TUI row carries the harness description (Claim 8).

**Evidence:** `PROBES/baseline.jsonl:1`, `PROBES/tty.raw.after`, `FC/an.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 18** (`docs/working/research-2026-12-15-which-code-review-runs.md:73`): "The built-in sits next to it in the registry as `ultrareview` and `security-review`" says the built-in is registered under those names. They are separate commands, and the built-in `code-review` has its own entry (safe mode). Reword as "the other review commands `ultrareview` and `security-review` are separate entries, present in every run".
- **Claim 24a** (`docs/working/research-2026-12-15-which-code-review-runs.md:103`): the rubric path breaks the naming rule. It should be `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md` (review date, plus the full branch slug with `research-`).

### Stale
- (none)

### Mostly Accurate
- **Claim 1** (`:5`): the roadmap item is now under "In flight". It was a Now item when filed.
- **Claim 3** (`:11`): the symlink is `~/.claude/skills` → `/opt/claude-workflows/skills`, not SKILL.md itself.
- **Claim 7** (`:16`): 7,147 is the JSON-encoded block length. The built-in prompt is 6,912 bytes, still about 2.5k tokens.
- **Claim 9a** (`:18`): only `workflows/pr-prep.md` writes `/code-review --loop-pass`. `review-fix-loop.md` defers to it.
- **Claim 22** (`:87`): the extra table row the grep matched (`docs/failure-patterns.md:76`) is about delimiter collisions, not mounts or headless auth.

### Unverifiable
- **Claim 24b** (`:103`, `:18`): the statement that this loop's passes loaded the harness skill is forward-dated. It needs the orchestrator's Skill-tool result for each pass, confirmed before merge.

---

## Goal-Alignment Note

The PR's goal is to establish, on 2.1.347, which `code-review` each call path reaches, and to close triage item A3 with no owner question. The live-run evidence supports that conclusion: every probe number, quoted string, envelope and cost checks out against the saved outputs, and the safe-mode control shows the probes can tell the two apart. None of the non-Verified claims touches the verdict:
- The two Incorrect items are a garbled side sentence (Claim 18) and a forward-dated rubric path that fails the naming rule (Claim 24a). Fix both before merge: 24a is a dead link that a gate or reader will follow, and 18 could lead a reader to think `/ultrareview` is the built-in `/code-review`.
- Claim 24b has to be made true by the loop itself, and confirmed by the orchestrator, for brief acceptance criterion 6 to be met.

Unflagged context a reader may want:
- The built-in ran as a forked agent under safe mode (Claim 10).
- The typed run's model invented tool output, because it had no tools (Claim 15).
- The TTY row carries a `3 free /ultrareview` badge (Claim 8).
